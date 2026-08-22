/// The Time Index — a derived projection of past Notes/Kallukal entries,
/// grouped by the day they were left behind.
///
/// This is a memory trail, not a calendar: only days containing entries
/// exist here, and empty months/years are simply absent. The model carries
/// references (ids + dates) never entry bodies.
library;

/// One day that holds at least one entry. [date] is midnight local time;
/// [entryIds] is ordered newest → oldest.
final class TimeIndexDay {
  final DateTime date;
  final List<String> entryIds;

  const TimeIndexDay({required this.date, required this.entryIds});
}

/// A month that holds at least one day. Ordered newest → oldest within its
/// year.
final class TimeIndexMonth {
  final int month;
  final List<TimeIndexDay> days;

  const TimeIndexMonth({required this.month, required this.days});

  int get entryCount =>
      days.fold(0, (total, day) => total + day.entryIds.length);
}

/// A year that holds at least one month. Ordered newest year first across
/// the whole index.
final class TimeIndexYear {
  final int year;
  final List<TimeIndexMonth> months;

  const TimeIndexYear({required this.year, required this.months});
}
