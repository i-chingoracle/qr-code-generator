import CommonTypes "common";

module {
  public type UserId = CommonTypes.UserId;
  public type Timestamp = CommonTypes.Timestamp;

  /// A saved QR code entry.
  /// `id`      — stable opaque Text key, unique per user
  /// `shareId` — globally unique Text key used for /qr/:shareId public redirect
  public type QrEntry = {
    id : Text;
    shareId : Text;
    userId : UserId;
    url : Text;
    generatedAt : Timestamp;
    notes : Text; // max 100 chars
    compositeImage : ?Text; // base64 data URL
  };

  /// A saved style preset.
  /// `id` — stable opaque Text key, unique per user
  public type StylePreset = {
    id : Text;
    userId : UserId;
    name : Text;
    dotColor : Text;
    bgColor : Text;
    logoData : ?Text; // base64 data URL
  };
};
