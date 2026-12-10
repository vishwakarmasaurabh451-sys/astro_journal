abstract interface class HomeLocalDataSource {
  Future<Map<String, dynamic>> fetchOverview();
}

class HomeMockDataSource implements HomeLocalDataSource {
  const HomeMockDataSource({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;

  @override
  Future<Map<String, dynamic>> fetchOverview() async {
    await Future<void>.delayed(latency);
    return {
      'profile': {
        'first_name': 'Saniya',
        'birth_date_time': '2004-02-20T09:32:00',
        'sun_sign': 'gemini',
        'element': 'Air',
        'modality': 'Mutable',
        'ruling_planet': 'Mercury',
      },
      'goals': <Map<String, dynamic>>[],
      'horoscope': {
        'sign': 'gemini',
        'date': '2026-08-13',
        'summary':
            'Your natural curiosity is your strength today. Stay open to new '
            'ideas, but give yourself time to focus before making decisions.',
      },
      'numerology': {
        'lucky_number': 5,
        'guidance':
            'Stay open to unexpected opportunities. Trust your instincts, '
            'explore something new, and avoid overthinking your next move.',
      },
    };
  }
}
