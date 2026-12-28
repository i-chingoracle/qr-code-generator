import Map "mo:core/Map";
import List "mo:core/List";
import Set "mo:core/Set";
import Principal "mo:core/Principal";
import Timer "mo:core/Timer";
import Time "mo:core/Time";
import ProfileTypes "types/profile";
import ProfileLib "lib/profile";
import AnalyticsLib "lib/analytics";
import AnalyticsTypes "types/analytics";
import EmailLib "lib/email";
import TickerLib "lib/ticker";
import ProfileMixin "mixins/profile-api";
import AnalyticsMixin "mixins/analytics-api";
import EmailMixin "mixins/email-api";
import TickerMixin "mixins/ticker-api";
import StatsMixin "mixins/stats-api";
import Subscribers "mo:caffeineai-email-marketing/subscribers";
import UnsubscribeMixin "mo:caffeineai-email-marketing/unsubscribeMixin";
import EmailClient "mo:caffeineai-email/emailClient";
import Debug "mo:core/Debug";
import Text "mo:core/Text";





actor {
  // ── Admin ────────────────────────────────────────────────────────────────────
  var adminPrincipal : ?Principal = null;

  // ── Profile state ─────────────────────────────────────────────────────────
  // qrEntries: userId -> list of QR entries (primary store)
  let qrEntries = Map.empty<ProfileTypes.UserId, List.List<ProfileLib.QrEntry>>();
  // shareIdMap: shareId -> QrEntry — O(1) public redirect lookup
  let shareIdMap = Map.empty<Text, ProfileLib.QrEntry>();
  var nextEntryId : Nat = 0;

  // ── Style presets ─────────────────────────────────────────────────────────
  let stylePresets = Map.empty<ProfileTypes.UserId, List.List<ProfileLib.StylePreset>>();
  var nextPresetId : Nat = 0;

  // ── Analytics state ───────────────────────────────────────────────────────
  // clickCounts: shareId -> click count
  let clickCounts = Map.empty<Text, Nat>();
  // analyticsAccess: set of principals who have paid for analytics
  let analyticsAccess = Set.empty<Principal>();
  let analyticsPayments = List.empty<AnalyticsTypes.PaymentRecord>();

  // ── Email state ───────────────────────────────────────────────────────────
  let emailSignups = List.empty<EmailLib.EmailSignup>();
  let subscribers = Subscribers.new(["updates"]);
  let welcomeTopicId : Nat = 0;
  let dripTemplates = List.fromArray<EmailLib.DripTemplate>(EmailLib.defaultDripTemplates());
  let dripEmailLog = List.empty<EmailLib.DripEmailLog>();  // Tracks which subscribers have had the Welcome email sent (Option C: separate set)
  let cronErrorLog = List.empty<Text>();
  let welcomeSentSet = Set.empty<Text>();

  // ── Ticker state ──────────────────────────────────────────────────────────
  let tickerMessages = List.empty<TickerLib.TickerMessage>();
  var nextTickerId : Nat = 0;

  // ── State accessors (closures passed to mixins) ───────────────────────────
  func getAdmin() : ?Principal { adminPrincipal };
  func getNextEntryId() : Nat { nextEntryId };
  func setNextEntryId(n : Nat) { nextEntryId := n };
  func getNextPresetId() : Nat { nextPresetId };
  func setNextPresetId(n : Nat) { nextPresetId := n };
  func getNextTickerId() : Nat { nextTickerId };
  func setNextTickerId(n : Nat) { nextTickerId := n };
  func getWelcomeTopicId() : Nat { welcomeTopicId };

  // ── Mixins ────────────────────────────────────────────────────────────────

  include ProfileMixin(qrEntries, shareIdMap, getNextEntryId, setNextEntryId, stylePresets, getNextPresetId, setNextPresetId);
  include AnalyticsMixin(clickCounts, analyticsAccess, analyticsPayments, getAdmin, qrEntries, shareIdMap);
  include EmailMixin(emailSignups, getAdmin, subscribers, getWelcomeTopicId, dripTemplates, dripEmailLog, welcomeSentSet);
  include TickerMixin(tickerMessages, getNextTickerId, setNextTickerId, getAdmin);
  include StatsMixin(qrEntries, getAdmin);
  include UnsubscribeMixin(subscribers);

  // ── Admin claim ───────────────────────────────────────────────────────────
  /// First caller claims admin permanently.
  public shared ({ caller }) func claimAdmin() : async Bool {
    switch (adminPrincipal) {
      case (null) { adminPrincipal := ?caller; true };
      case (?_) { false };
    };
  };

  public query func getAdminPrincipal() : async ?Principal {
    adminPrincipal;
  };

  /// Admin query — returns recent cron error log entries for debugging.
  public shared query ({ caller }) func getCronErrorLog() : async [Text] {
    switch (adminPrincipal) {
      case (?admin) { if (not Principal.equal(caller, admin)) return [] };
      case null { return [] };
    };
    cronErrorLog.toArray();
  };

  // ── HTTP endpoints (robots.txt + sitemap.xml) ─────────────────────────────
  public query func http_request(req : {
    url : Text;
    method : Text;
    headers : [(Text, Text)];
    body : Blob;
  }) : async {
    status_code : Nat16;
    headers : [(Text, Text)];
    body : Blob;
    streaming_strategy : ?{
      #Callback : {
        callback : shared query ({ token : Blob }) -> async {
          body : Blob;
          token : ?Blob;
        };
        token : Blob;
      };
    };
    upgrade : ?Bool;
  } {
    let robotsTxt : Text = "User-agent: *\nAllow: /\n";
    let sitemapXml : Text = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
      # "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n"
      # "  <url><loc>https://qr-gen.space/</loc></url>\n"
      # "  <url><loc>https://qr-gen.space/my-qrs</loc></url>\n"
      # "  <url><loc>https://qr-gen.space/admin</loc></url>\n"
      # "</urlset>\n";

    if (req.url == "/robots.txt") {
      {
        status_code = 200;
        headers = [("content-type", "text/plain")];
        body = robotsTxt.encodeUtf8();
        streaming_strategy = null;
        upgrade = null;
      };
    } else if (req.url == "/sitemap.xml") {
      {
        status_code = 200;
        headers = [("content-type", "application/xml")];
        body = sitemapXml.encodeUtf8();
        streaming_strategy = null;
        upgrade = null;
      };
    } else {
      {
        status_code = 404;
        headers = [("content-type", "text/plain")];
        body = "Not found".encodeUtf8();
        streaming_strategy = null;
        upgrade = null;
      };
    };
  };

  // ── Unified drip cron (daily) ──────────────────────────────────────────────
  // Runs once per day. For each (signup, template) pair, sends the email
  // once signup.signedUpAt + delayMinutes has elapsed and it hasn't been sent.
  // Uses dripEmailLog to prevent re-sends. fromUsername must be "no-reply".
  ignore Timer.recurringTimer<system>(#nanoseconds(86_400_000_000_000), func() : async () {
    let nowNs = Time.now();
    let minNs : Int = 60_000_000_000; // 1 minute in nanoseconds
    let signups = EmailLib.getSignups(emailSignups);
    let templates = EmailLib.getDripTemplates(dripTemplates);
    for (signup in signups.vals()) {
      for (tmpl in templates.vals()) {
        let dueAtNs : Int = signup.signedUpAt + (tmpl.delayMinutes : Int) * minNs;
        if (nowNs >= dueAtNs and not EmailLib.hasReceivedTemplate(dripEmailLog, signup.email, tmpl.id)) {
          let personalizedSubject = tmpl.subject.replace(#text "{{firstName}}", signup.firstName);
          let personalizedBody = tmpl.htmlBody.replace(#text "{{firstName}}", signup.firstName);
          let result = await EmailClient.sendMarketingEmail(
            welcomeTopicId,
            "no-reply",
            [{ email = signup.email; substitutions = null }],
            personalizedSubject,
            personalizedBody,
          );
          switch (result) {
            case (#ok) {
              if (tmpl.id == 0) { EmailLib.markWelcomeSent(welcomeSentSet, signup.email) };
              EmailLib.appendDripLog(dripEmailLog, signup.email, tmpl.id, tmpl.version);
              Debug.print("Drip email sent: template=" # tmpl.name # " to=" # signup.email);
            };
            case (#err(e)) {
              let errMsg = "Drip email failed: template=" # tmpl.name # " to=" # signup.email # " err=" # e;
              Debug.print(errMsg);
              if (cronErrorLog.size() < 100) {
                cronErrorLog.add(errMsg);
              };
            };
          };
        };
      };
    };
  });
};
