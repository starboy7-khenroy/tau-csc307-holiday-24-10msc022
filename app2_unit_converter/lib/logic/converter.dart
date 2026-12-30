enum Category { temperature, length, weight }

const units = {
  Category.temperature: ['°C', '°F'],
  Category.length: ['m', 'ft', 'cm'],
  Category.weight: ['kg', 'lb'],
};

// How many metres or kilograms one of each unit is.
const _factors = {
  'm': 1.0,
  'ft': 0.3048,
  'cm': 0.01,
  'kg': 1.0,
  'lb': 0.45359237,
};

double convert(double value, String from, String to) {
  if (from == to) return value;
  if (from == '°C' && to == '°F') return value * 9 / 5 + 32;
  if (from == '°F' && to == '°C') return (value - 32) * 5 / 9;
  return value * _factors[from]! / _factors[to]!;
}
