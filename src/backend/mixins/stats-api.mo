import Map "mo:core/Map";
import List "mo:core/List";
import Principal "mo:core/Principal";
import ProfileTypes "../types/profile";
import ProfileLib "../lib/profile";
import StatsLib "../lib/stats";
import StatsTypes "../types/stats";

mixin (
  qrEntries : Map.Map<ProfileTypes.UserId, List.List<ProfileLib.QrEntry>>,
  getAdmin : () -> ?Principal,
) {
  /// Admin only — aggregate daily stats for all users (last 30 days).
  public query ({ caller }) func getAdminStats() : async [StatsTypes.DayStat] {
    switch (getAdmin()) {
      case (?admin) { if (not Principal.equal(caller, admin)) return [] };
      case null { return [] };
    };
    StatsLib.getAdminStats(qrEntries);
  };

  /// Admin only — per-user total QR code counts.
  public query ({ caller }) func getAllUserStats() : async [StatsTypes.UserStat] {
    switch (getAdmin()) {
      case (?admin) { if (not Principal.equal(caller, admin)) return [] };
      case null { return [] };
    };
    StatsLib.getAllUserStats(qrEntries);
  };

  /// Authenticated user — their own daily stats (last 30 days).
  public query ({ caller }) func getMyStats() : async [StatsTypes.DayStat] {
    StatsLib.getMyStats(qrEntries, caller);
  };
};
