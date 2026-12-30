// The first day of the week where the learner is (spec 5.4). The country
// decides it, whatever language the phone is in: an English phone in Türkiye
// starts on Monday. From Unicode CLDR 49, supplemental weekData.firstDay;
// every country not listed starts on Monday.
import 'dart:ui' show Locale;

const _sunday =
    'AG AS BD BR BS BT BW BZ CA CO DM DO ET GT GU HK HN ID IL IN IS JM JP KE KH KR LA MH MM MO MT MX MZ NI NP PA PE '
    'PH PK PR PT PY SA SG SV TH TT TW UM US VE VI WS YE ZA ZW';
const _saturday = 'AF BH DJ DZ EG IQ IR JO KW LY OM QA SD SY';
const _friday = 'MV';

/// The country most speakers mean when a phone gives only a language, for the
/// interface languages whose week does not start on Monday.
const _likelyCountry = {'en': 'US', 'pt': 'BR', 'id': 'ID'};

/// DateTime.monday … DateTime.sunday for [device].
int firstDayOfWeek(Locale device) {
  final given = device.countryCode;
  final country = given == null || given.isEmpty ? _likelyCountry[device.languageCode] : given;
  if (country == null) return DateTime.monday;
  bool among(String list) => list.split(' ').contains(country.toUpperCase());
  if (among(_sunday)) return DateTime.sunday;
  if (among(_saturday)) return DateTime.saturday;
  if (among(_friday)) return DateTime.friday;
  return DateTime.monday;
}
