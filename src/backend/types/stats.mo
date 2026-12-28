module {
  /// A single day's QR code generation count.
  public type DayStat = {
    date : Text; // YYYY-MM-DD
    count : Nat;
  };

  /// Per-user summary for admin statistics.
  public type UserStat = {
    userId : Text; // Principal as Text
    total : Nat;
  };
};
