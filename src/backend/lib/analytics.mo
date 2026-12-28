import Map "mo:core/Map";
import List "mo:core/List";
import Set "mo:core/Set";
import Principal "mo:core/Principal";
import AnalyticsTypes "../types/analytics";
import Time "mo:core/Time";

module {
  /// clickCounts: shareId -> click count
  public type ClickMap = Map.Map<Text, Nat>;
  /// analyticsAccess: set of principals who have paid
  public type AccessSet = Set.Set<Principal>;
  public type PaymentList = List.List<AnalyticsTypes.PaymentRecord>;

  /// Increment click count for shareId; fire-and-forget (no return value used by caller).
  public func recordClick(clicks : ClickMap, shareId : Text) : () {
    let current = switch (clicks.get(shareId)) {
      case (?n) { n };
      case null { 0 };
    };
    clicks.add(shareId, current + 1);
  };

  public func getClickCount(clicks : ClickMap, shareId : Text) : Nat {
    switch (clicks.get(shareId)) {
      case (?n) { n };
      case null { 0 };
    };
  };

  /// Return [(shareId, clickCount)] for all provided shareIds.
  public func getClickCountsForShareIds(clicks : ClickMap, shareIds : [Text]) : [(Text, Nat)] {
    shareIds.map<Text, (Text, Nat)>(func(sid) {
      let count = switch (clicks.get(sid)) {
        case (?n) { n };
        case null { 0 };
      };
      (sid, count);
    });
  };

  /// Record a confirmed ICP payment and add principal to access set.
  public func recordPayment(
    payments : PaymentList,
    access : AccessSet,
    userId : Principal,
    amountE8s : Nat,
  ) {
    let record : AnalyticsTypes.PaymentRecord = {
      userId;
      timestamp = Time.now();
      amountE8s;
    };
    payments.add(record);
    access.add(userId);
  };

  /// Returns true if principal is in the access set.
  public func hasAnalyticsAccess(access : AccessSet, userId : Principal) : Bool {
    access.contains(userId);
  };

  public func getAllPayments(payments : PaymentList) : [AnalyticsTypes.PaymentRecord] {
    payments.toArray();
  };
};
