import List "mo:core/List";
import Principal "mo:core/Principal";
import Runtime "mo:core/Runtime";
import Text "mo:core/Text";
import EmailLib "../lib/email";
import Subscribers "mo:caffeineai-email-marketing/subscribers";
import EmailClient "mo:caffeineai-email/emailClient";

import Set "mo:core/Set";

mixin (
  emailSignups : List.List<EmailLib.EmailSignup>,
  getAdmin : () -> ?Principal,
  subscribers : Subscribers.State,
  getWelcomeTopicId : () -> Nat,
  dripTemplates : List.List<EmailLib.DripTemplate>,
  dripEmailLog : List.List<EmailLib.DripEmailLog>,
  welcomeSentSet : Set.Set<Text>,
) {
  func requireAdmin(caller : Principal) {
    switch (getAdmin()) {
      case (?admin) {
        if (not Principal.equal(caller, admin)) {
          Runtime.trap("Unauthorized: admin only");
        };
      };
      case null { Runtime.trap("No admin configured") };
    };
  };

  /// Public — anyone can sign up; welcome email sent immediately.
  /// Public — anyone can sign up. Welcome email is sent by 5-minute cron after 5-minute delay.
  public shared func signUpForEmail(firstName : Text, email : Text) : async Bool {
    if (firstName.size() == 0 or firstName.size() > 100) { return false };
    if (not email.contains(#char '@') or email.size() > 254) { return false };
    if (EmailLib.alreadySignedUp(emailSignups, email)) { return false };
    ignore EmailLib.addSignup(emailSignups, firstName, email);
    // Subscribe in email-marketing platform
    ignore Subscribers.add(subscribers, getWelcomeTopicId(), email);
    true;
  };

  /// Admin only — returns full signup list.
  public shared query ({ caller }) func getEmailSignups() : async [EmailLib.EmailSignup] {
    requireAdmin(caller);
    EmailLib.getSignups(emailSignups);
  };

  /// Admin only — removes a subscriber by email.
  public shared ({ caller }) func removeEmailSignup(email : Text) : async Bool {
    requireAdmin(caller);
    Subscribers.removeFromAllTopics(subscribers, email);
    EmailLib.removeDripLogsForEmail(dripEmailLog, email);
    EmailLib.removeFromWelcomeSentSet(welcomeSentSet, email);
    EmailLib.removeSignup(emailSignups, email);
  };

  /// Admin only — sends a broadcast to all subscribers.
  public shared ({ caller }) func broadcastToSubscribers(subject : Text, body : Text) : async Text {
    requireAdmin(caller);
    let bodyWithUnsub = body # "<br><br><a href='{{UNSUBSCRIBE_URL}}'>Unsubscribe</a>";
    let signups = EmailLib.getSignups(emailSignups);
    let recipients = signups.map<EmailLib.EmailSignup, { email : Text; substitutions : ?[(Text, Text)] }>(
      func(s) { { email = s.email; substitutions = null } }
    );
    if (recipients.size() == 0) { return "No subscribers to send to" };
    let result = await EmailClient.sendMarketingEmail(
      getWelcomeTopicId(),
      "no-reply",
      recipients,
      subject,
      bodyWithUnsub,
    );
    switch (result) {
      case (#ok) { "Broadcast sent to " # recipients.size().toText() # " subscribers" };
      case (#err(e)) { "Failed to send broadcast: " # e };
    };
  };

  /// Query — returns all drip templates (no admin guard needed for display).
  public shared query func getDripTemplates() : async [EmailLib.DripTemplate] {
    EmailLib.getDripTemplates(dripTemplates);
  };

  /// Admin only — updates a drip template by id.
  public shared ({ caller }) func updateDripTemplate(id : Nat, subject : Text, htmlBody : Text) : async Bool {
    requireAdmin(caller);
    EmailLib.updateDripTemplate(dripTemplates, id, subject, htmlBody);
  };

  /// Admin only — returns the full drip email log.
  public shared query ({ caller }) func getDripEmailLog() : async [EmailLib.DripEmailLog] {
    requireAdmin(caller);
    EmailLib.getDripEmailLog(dripEmailLog);
  };
};
