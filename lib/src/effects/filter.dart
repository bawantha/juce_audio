/// Filter types
enum FilterType { lowPass, highPass, bandPass, notch }

/// Filter parameters
class FilterParameters {
  final FilterType type;
  final double frequency;
  final double resonance;

  const FilterParameters({
    this.type = FilterType.lowPass,
    this.frequency = 1000.0,
    this.resonance = 1.0,
  });
}

/// Filter effect processor
class Filter {
  final String effectId;
  final FilterParameters parameters;

  const Filter(this.effectId, this.parameters);
}
