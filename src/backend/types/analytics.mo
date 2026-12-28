import CommonTypes "common";

module {
  public type UserId = CommonTypes.UserId;
  public type Timestamp = CommonTypes.Timestamp;

  /// Records a confirmed ICP payment for analytics access (one-time, 0.5 ICP).
  public type PaymentRecord = {
    userId : UserId;
    timestamp : Timestamp;
    amountE8s : Nat;
  };
};
