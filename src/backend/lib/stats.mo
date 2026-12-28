import Map "mo:core/Map";
import List "mo:core/List";
import Int "mo:core/Int";
import ProfileTypes "../types/profile";
import StatsTypes "../types/stats";

module {
  /// Convert days-since-Unix-epoch (1970-01-01) to a YYYY-MM-DD Text label.
  /// Uses pure integer arithmetic — no external date libraries required.
  func dayIndexToDate(dayIndex : Int) : Text {
    // Shift epoch to 1 March 0000 so leap years are at end of each 400-year cycle
    let z : Int = dayIndex + 719_468;
    let era : Int = (if (z >= 0) z else z - 146_096) / 146_097;
    let doe : Int = z - era * 146_097;                          // day of era [0, 146096]
    let yoe : Int = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365; // year of era [0, 399]
    let y   : Int = yoe + era * 400;
    let doy : Int = doe - (365 * yoe + yoe / 4 - yoe / 100);   // day of year [0, 365]
    let mp  : Int = (5 * doy + 2) / 153;                        // month prime
    let d   : Int = doy - (153 * mp + 2) / 5 + 1;              // day [1, 31]
    let m   : Int = mp + (if (mp < 10) 3 else -9);              // month [1, 12]
    let yr  : Int = y + (if (m <= 2) 1 else 0);                 // year
    let pad2 = func(n : Int) : Text {
      let s = Int.abs(n).toText();
      if (s.size() == 1) { "0" # s } else { s };
    };
    yr.toText() # "-" # pad2(m) # "-" # pad2(d);
  };
  public type QrEntry = ProfileTypes.QrEntry;
  public type UserId = ProfileTypes.UserId;
  public type DayStat = StatsTypes.DayStat;
  public type UserStat = StatsTypes.UserStat;

  /// Aggregate daily stats across all users (last 30 days).
  public func getAdminStats(
    qrEntries : Map.Map<UserId, List.List<QrEntry>>
  ) : [DayStat] {
    // Aggregate QR codes created per day (YYYY-MM-DD) across all users
    let dayCounts = Map.empty<Text, Nat>();
    let dayNs : Int = 86_400_000_000_000;
    for ((_uid, entries) in qrEntries.entries()) {
      for (entry in entries.values()) {
        let dayIndex : Int = entry.generatedAt / dayNs;
        let dayKey = dayIndexToDate(dayIndex);
        let prev = switch (dayCounts.get(dayKey)) { case (?n) n; case null 0 };
        dayCounts.add(dayKey, prev + 1);
      };
    };
    dayCounts.entries()
      |> _.toArray()
      |> _.map<(Text, Nat), DayStat>(func((date, count)) { { date; count } });
  };

  /// Per-user daily stats (last 30 days).
  public func getMyStats(
    qrEntries : Map.Map<UserId, List.List<QrEntry>>,
    userId : UserId,
  ) : [DayStat] {
    let dayCounts = Map.empty<Text, Nat>();
    let dayNs : Int = 86_400_000_000_000;
    switch (qrEntries.get(userId)) {
      case (?entries) {
        for (entry in entries.values()) {
          let dayIndex : Int = entry.generatedAt / dayNs;
          let dayKey = dayIndexToDate(dayIndex);
          let prev = switch (dayCounts.get(dayKey)) { case (?n) n; case null 0 };
          dayCounts.add(dayKey, prev + 1);
        };
      };
      case null {};
    };
    dayCounts.entries()
      |> _.toArray()
      |> _.map<(Text, Nat), DayStat>(func((date, count)) { { date; count } });
  };

  /// Per-user total QR code counts across all users (for admin table).
  public func getAllUserStats(
    qrEntries : Map.Map<UserId, List.List<QrEntry>>
  ) : [UserStat] {
    qrEntries.entries()
      |> _.toArray()
      |> _.map<(UserId, List.List<QrEntry>), UserStat>(
           func((uid, entries)) {
             { userId = uid.toText(); total = entries.size() };
           }
         );
  };
};
