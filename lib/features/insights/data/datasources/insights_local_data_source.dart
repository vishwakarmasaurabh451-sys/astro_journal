abstract interface class InsightsLocalDataSource {
  Future<Map<String, dynamic>> fetchProfile();

  Future<Map<String, dynamic>> fetchReport(String period);
}

class InsightsMockDataSource implements InsightsLocalDataSource {
  const InsightsMockDataSource({
    this.latency = const Duration(milliseconds: 220),
  });

  final Duration latency;

  static const _profile = {
    'full_name': 'Gilli Gaurav Singh',
    'birth_date': '2001-09-22',
    'sun_sign': 'cancer',
    'moon_sign': 'leo',
    'destiny_number': 7,
    'destiny_archetype': 'The Seeker',
  };

  static const _leoFact =
      'Leo is ruled by the Sun ☀️, which is why it’s traditionally associated '
      'with confidence, creativity, warmth, and a natural desire to shine.';

  static const _reports = <String, Map<String, dynamic>>{
    'yesterday': {
      'focus_area': 'Rest',
      'horoscope':
          'You gave a lot of yourself to others. Notice where your energy '
          'went and gently reclaim a little of it for your own plans and '
          'the people who refill your cup.',
      'favourable_direction': 'East',
      'lucky_colour': 'Pink',
      'fun_fact':
          'The Sun spends roughly a month in each sign, crossing all twelve '
          'constellations of the zodiac over the course of a year.',
      'lucky_number': 3,
      'guidance':
          'Look back without judgement. Yesterday’s small wins deserve as much '
          'attention as the moments you wish had gone differently.',
    },
    'today': {
      'focus_area': 'Career',
      'horoscope':
          'Give yourself time to heal and focus on your well-being today. '
          'Avoid unhealthy habits and choose nourishing foods. Stay '
          'patient—positive career opportunities are on the way, while '
          'love brings warmth and connection.',
      'favourable_direction': 'North',
      'lucky_colour': 'Pink',
      'fun_fact': _leoFact,
      'lucky_number': 5,
      'guidance':
          'Stay open to unexpected opportunities. Trust your instincts, '
          'explore something new, and avoid overthinking your next move.',
    },
    'tomorrow': {
      'focus_area': 'Love',
      'horoscope':
          'Conversations flow more easily tomorrow. Say the kind thing you '
          'have been holding back—someone close is waiting to hear it, and '
          'your honesty will be met with warmth.',
      'favourable_direction': 'West',
      'lucky_colour': 'Pink',
      'fun_fact':
          'Leo’s brightest star, Regulus, sits almost exactly on the ecliptic, '
          'so the Moon and planets often pass right by it.',
      'lucky_number': 8,
      'guidance':
          'Plan one meaningful conversation and one quiet hour. Balance '
          'between the two will keep your energy steady.',
    },
    'week': {
      'focus_area': 'Growth',
      'horoscope':
          'A steady week for building habits. Mid-week brings clarity on a '
          'decision you have been circling; act on it before the weekend '
          'and let the rest unfold at its own pace.',
      'favourable_direction': 'South',
      'lucky_colour': 'Pink',
      'fun_fact':
          'Cancer is the only zodiac sign traditionally ruled by the Moon, '
          'linking it with intuition, memory and home.',
      'lucky_number': 2,
      'guidance':
          'Choose one habit to protect all week. Consistency matters more '
          'than intensity right now.',
    },
    'month': {
      'focus_area': 'Finance',
      'horoscope':
          'This month rewards patience with money and time. Review what you '
          'spend on autopilot, and redirect it toward something that '
          'genuinely moves you forward.',
      'favourable_direction': 'North',
      'lucky_colour': 'Pink',
      'fun_fact':
          'A full lunar cycle lasts about 29.5 days, which is where the idea '
          'of a “month” originally comes from.',
      'lucky_number': 9,
      'guidance':
          'Set a single intention for the month and revisit it every Sunday. '
          'Small reviews keep big goals within reach.',
    },
  };

  @override
  Future<Map<String, dynamic>> fetchProfile() async {
    await Future<void>.delayed(latency);
    return _profile;
  }

  @override
  Future<Map<String, dynamic>> fetchReport(String period) async {
    await Future<void>.delayed(latency);
    final report = _reports[period];
    if (report == null) throw StateError('No mock report for "$period"');
    return {...report, 'period': period};
  }
}
