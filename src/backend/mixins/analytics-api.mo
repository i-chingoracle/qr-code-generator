import Map "mo:core/Map";
import List "mo:core/List";
import Set "mo:core/Set";
import Principal "mo:core/Principal";
import ProfileTypes "../types/profile";
import ProfileLib "../lib/profile";
import AnalyticsLib "../lib/analytics";
import AnalyticsTypes "../types/analytics";
import Nat64 "mo:core/Nat64";
import Error "mo:core/Error";
import Runtime "mo:core/Runtime";

mixin (
  clicks : AnalyticsLib.ClickMap,
  analyticsAccess : AnalyticsLib.AccessSet,
  payments : AnalyticsLib.PaymentList,
  getAdmin : () -> ?Principal,
  qrEntries : Map.Map<ProfileTypes.UserId, List.List<ProfileLib.QrEntry>>,
  shareIdMap : Map.Map<Text, ProfileLib.QrEntry>,
) {
  /// Public query — O(1) lookup via shareIdMap. Returns the target URL and entryId if found.
  public shared query func getQrForRedirect(shareId : Text) : async ?{ url : Text; entryId : Text } {
    switch (shareIdMap.get(shareId)) {
      case (?entry) { ?{ url = entry.url; entryId = entry.id } };
      case null { null };
    };
  };

  /// Fire-and-forget update — increments click count for shareId.
  public shared func recordQrClick(shareId : Text) : async () {
    AnalyticsLib.recordClick(clicks, shareId);
  };

  /// Returns [(shareId, clickCount)] for all of the caller's QR codes.
  public shared query ({ caller }) func getMyClickCounts() : async [(Text, Nat)] {
    let entries = switch (qrEntries.get(caller)) {
      case (?list) { list.toArray() };
      case null { [] };
    };
    let shareIds = entries.map(func(e) { e.shareId });
    AnalyticsLib.getClickCountsForShareIds(clicks, shareIds);
  };

  /// Returns true if the caller has paid for analytics access (or is admin).
  public shared query ({ caller }) func getAnalyticsAccess() : async Bool {
    switch (getAdmin()) {
      case (?admin) { Principal.equal(caller, admin) or AnalyticsLib.hasAnalyticsAccess(analyticsAccess, caller) };
      case null { AnalyticsLib.hasAnalyticsAccess(analyticsAccess, caller) };
    };
  };

  /// Verifies an ICP ledger block and unlocks analytics for the caller.
  public shared ({ caller }) func unlockAnalytics(blockHeight : Nat64) : async { #ok; #err : Text } {
    let ledger = actor "ryjl3-tyaaa-aaaaa-aaaba-cai" : actor {
      query_blocks : ({ start : Nat64; length : Nat64 }) -> async {
        blocks : [{
          transaction : {
            operation : ?{
              #Transfer : {
                to : Blob;
                from : Blob;
                amount : { e8s : Nat64 };
              };
              #Mint : { to : Blob; amount : { e8s : Nat64 } };
              #Burn : { from : Blob; amount : { e8s : Nat64 } };
            };
          };
        }];
      };
    };
    try {
      let result = await ledger.query_blocks({ start = blockHeight; length = 1 });
      switch (result.blocks[0].transaction.operation) {
        case (?
          #Transfer({
            to = _;
            from;
            amount;
          })
        ) {
          let selfBlob = caller.toBlob();
          if (from != selfBlob) {
            return #err("Block sender does not match caller");
          };
          let amountE8s = amount.e8s.toNat();
          if (amountE8s < 50_000_000) {
            return #err("Minimum payment is 0.5 ICP (50,000,000 e8s)");
          };
          AnalyticsLib.recordPayment(payments, analyticsAccess, caller, amountE8s);
          #ok;
        };
        case _ {
          #err("Block is not a transfer transaction");
        };
      };
    } catch (e) {
      #err("Ledger query failed: " # e.message());
    };
  };

  /// Admin-only — returns all payment records.
  public shared query ({ caller }) func getPaymentLedger() : async [AnalyticsTypes.PaymentRecord] {
    switch (getAdmin()) {
      case (?admin) {
        if (not Principal.equal(caller, admin)) {
          Runtime.trap("Unauthorized: admin only");
        };
      };
      case null { Runtime.trap("No admin configured") };
    };
    AnalyticsLib.getAllPayments(payments);
  };
};
