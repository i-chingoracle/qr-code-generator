import CommonTypes "common";

module {
  public type Timestamp = CommonTypes.Timestamp;

  public type EmailSignup = {
    firstName : Text;
    email : Text;
    signedUpAt : Timestamp;
  };

  /// Drip email template (id 0=Welcome, 1=Update1, 2=Update2, 3=Update3).
  public type DripTemplate = {
    id : Nat;
    name : Text;
    delayMinutes : Nat;
    subject : Text;
    htmlBody : Text;
    version : Nat;
    updatedAt : Timestamp;
  };

  /// Records which drip template was sent to which subscriber.
  public type DripEmailLog = {
    subscriberEmail : Text;
    templateId : Nat;
    versionSent : Nat;
    sentAt : Timestamp;
  };
};
