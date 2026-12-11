/// How far ahead the app tells the future. dinesh: about 10 years is
/// enough; nobody can say what happens 100 years from now, and the person
/// may not be alive by then.
library;

/// Years ahead of today that palapala and dasha lists reach.
const forecastYears = 10;

/// The last day the app predicts for: [now] + [forecastYears].
DateTime forecastEnd(DateTime now) =>
    DateTime.utc(now.year + forecastYears, now.month, now.day);

/// True if something that starts at [start] is within the forecast reach.
bool inForecast(DateTime start, DateTime now) => !start.isAfter(forecastEnd(now));
