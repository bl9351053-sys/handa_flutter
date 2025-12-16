class ForecastDay {
  final String? date;
  final double? actual;
  final double? forecast;

  ForecastDay({this.date, this.actual, this.forecast});

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ForecastDay(
      date: json['date']?.toString(),
      actual: parseDouble(json['actual']),
      forecast: parseDouble(json['forecast']),
    );
  }
}
