enum ReminderKind { pill, measurement, appointment, other }

enum FrequencyPreset { everyday, monToFri, custom }

/// 1=Mon ... 7=Sun (kao DateTime.weekday)
typedef Weekdays = List<int>;

const Weekdays weekdaysEveryday = [1, 2, 3, 4, 5, 6, 7];
const Weekdays weekdaysMonToFri = [1, 2, 3, 4, 5];

enum MeasurementType {
  bloodSugar, // mmol/L
  oxygen, // %
  bloodPressure, // mmHg
  pulse, // bpm
  weight, // kg
  temperature // °C
}
