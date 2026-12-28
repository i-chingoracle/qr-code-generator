import List "mo:core/List";
import Time "mo:core/Time";
import EmailTypes "../types/email";
import Set "mo:core/Set";

module {
  public type EmailSignup = EmailTypes.EmailSignup;
  public type DripTemplate = EmailTypes.DripTemplate;
  public type DripEmailLog = EmailTypes.DripEmailLog;

  // ── Signup helpers ───────────────────────────────────────────────────────────

  /// Returns false if email already exists; otherwise adds and returns true.
  public func addSignup(
    signups : List.List<EmailSignup>,
    firstName : Text,
    email : Text,
  ) : Bool {
    if (alreadySignedUp(signups, email)) { return false };
    signups.add({ firstName; email; signedUpAt = Time.now() });
    true;
  };

  public func getSignups(signups : List.List<EmailSignup>) : [EmailSignup] {
    signups.toArray();
  };

  public func removeSignup(signups : List.List<EmailSignup>, email : Text) : Bool {
    var found = false;
    let filtered = signups.filter(func(s : EmailSignup) : Bool {
      if (s.email == email) { found := true; false } else true
    });
    signups.clear();
    signups.append(filtered);
    found;
  };

  public func alreadySignedUp(signups : List.List<EmailSignup>, email : Text) : Bool {
    signups.find(func(s : EmailSignup) : Bool { s.email == email }) != null;
  };

  // ── Drip template helpers ────────────────────────────────────────────────────

  /// Returns the default 4-template drip sequence.
  /// delayMinutes: 0=Welcome (immediate), 14400=Update1 (10 days), 43200=Update2 (30 days), 57600=Update3 (40 days).
  public func defaultDripTemplates() : [DripTemplate] {
    let now = Time.now();
    [
      { id = 0; name = "Welcome"; delayMinutes = 0; subject = "Welcome to QR Gen!"; htmlBody = "<p>Hi {{firstName}}, welcome to QR Gen! Start generating your QR codes today.</p><br><br><a href=\"{{UNSUBSCRIBE_URL}}\">Unsubscribe</a>"; version = 0; updatedAt = now },
      { id = 1; name = "Update 1"; delayMinutes = 14400; subject = "How are your QR codes performing?"; htmlBody = "<p>Hi {{firstName}}, it has been 10 days! Check your analytics to see how your QR codes are performing.</p><br><br><a href=\"{{UNSUBSCRIBE_URL}}\">Unsubscribe</a>"; version = 0; updatedAt = now },
      { id = 2; name = "Update 2"; delayMinutes = 43200; subject = "Unlock the full power of QR Gen"; htmlBody = "<p>Hi {{firstName}}, 30 days in! Upgrade to analytics to get full click tracking for all your QR codes.</p><br><br><a href=\"{{UNSUBSCRIBE_URL}}\">Unsubscribe</a>"; version = 0; updatedAt = now },
      { id = 3; name = "Update 3"; delayMinutes = 57600; subject = "You are a QR Gen pro!"; htmlBody = "<p>Hi {{firstName}}, 40 days with QR Gen! Share your QR codes everywhere and track your results.</p><br><br><a href=\"{{UNSUBSCRIBE_URL}}\">Unsubscribe</a>"; version = 0; updatedAt = now },
    ];
  };

  public func getDripTemplates(templates : List.List<DripTemplate>) : [DripTemplate] {
    templates.toArray();
  };

  public func updateDripTemplate(
    templates : List.List<DripTemplate>,
    id : Nat,
    subject : Text,
    htmlBody : Text,
  ) : Bool {
    var found = false;
    let now = Time.now();
    templates.mapInPlace(func(t : DripTemplate) : DripTemplate {
      if (t.id == id) {
        found := true;
        { t with subject; htmlBody; version = t.version + 1; updatedAt = now };
      } else { t };
    });
    found;
  };

  // ── Drip log helpers ─────────────────────────────────────────────────────────

  public func hasReceivedTemplate(
    log : List.List<DripEmailLog>,
    subscriberEmail : Text,
    templateId : Nat,
  ) : Bool {
    log.find(func(e : DripEmailLog) : Bool {
      e.subscriberEmail == subscriberEmail and e.templateId == templateId
    }) != null;
  };

  public func appendDripLog(
    log : List.List<DripEmailLog>,
    subscriberEmail : Text,
    templateId : Nat,
    versionSent : Nat,
  ) {
    log.add({ subscriberEmail; templateId; versionSent; sentAt = Time.now() });
  };

  public func getDripEmailLog(log : List.List<DripEmailLog>) : [DripEmailLog] {
    log.toArray();
  };

  public func removeDripLogsForEmail(log : List.List<DripEmailLog>, email : Text) {
    let filtered = log.filter(func(e : DripEmailLog) : Bool { e.subscriberEmail != email });
    log.clear();
    log.append(filtered);
  };

  // ── Welcome-sent tracking (separate set, no migration needed) ───────────────

  /// Returns true if this email has already had the Welcome email dispatched.
  public func hasWelcomeSent(welcomeSentSet : Set.Set<Text>, email : Text) : Bool {
    welcomeSentSet.contains(email);
  };

  /// Marks this email as having received the Welcome email.
  public func markWelcomeSent(welcomeSentSet : Set.Set<Text>, email : Text) {
    welcomeSentSet.add(email);
  };

  /// Removes a subscriber from the welcome-sent set (cleanup on delete).
  public func removeFromWelcomeSentSet(welcomeSentSet : Set.Set<Text>, email : Text) {
    welcomeSentSet.remove(email);
  };
};
