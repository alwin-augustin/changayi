/// Malayalam date rendering — "18 ജൂലൈ 2026".
///
/// The app speaks Malayalam everywhere; a system-formatted "18 Jul 2026"
/// is the one place print sneaks back in. Month names are written out in
/// the same voice as the rest of the page; day and year keep Latin digits,
/// which is how dates are commonly handwritten in Malayalam.
library;

const List<String> _mlMonths = [
  'ജനുവരി',
  'ഫെബ്രുവരി',
  'മാർച്ച്',
  'ഏപ്രിൽ',
  'മേയ്',
  'ജൂൺ',
  'ജൂലൈ',
  'ഓഗസ്റ്റ്',
  'സെപ്റ്റംബർ',
  'ഒക്ടോബർ',
  'നവംബർ',
  'ഡിസംബർ',
];

String formatMlDate(DateTime date) =>
    '${date.day} ${_mlMonths[date.month - 1]} ${date.year}';

String mlMonthFull(int month) => _mlMonths[month - 1];
