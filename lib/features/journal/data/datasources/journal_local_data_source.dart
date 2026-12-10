abstract interface class JournalLocalDataSource {
  Future<List<Map<String, dynamic>>> fetchEntries();

  Future<Map<String, dynamic>> insertEntry(Map<String, dynamic> entry);
}

class JournalMemoryDataSource implements JournalLocalDataSource {
  JournalMemoryDataSource({this.latency = const Duration(milliseconds: 200)});

  final Duration latency;
  int _nextId = 100;

  final List<Map<String, dynamic>> _rows = [
    {
      'id': '1',
      'title': 'A Day To Remember',
      'body':
          'Today felt like a good day to slow down. I finally made time for '
          'something I had been putting off for weeks.',
      'created_at': '2026-10-12T18:30:00',
    },
    {
      'id': '2',
      'title': 'A Thought To Keep',
      'body':
          'I’m learning to trust my own pace and enjoy the journey, '
          'not just the destination.',
      'created_at': '2026-10-10T18:30:00',
    },
    {
      'id': '3',
      'title': 'Something I Realized',
      'body':
          'Small steps can still move me closer to where I want to be, '
          'even on the slow days.',
      'created_at': '2026-10-09T18:30:00',
    },
    {
      'id': '4',
      'title': 'New Beginnings',
      'body':
          'The air is changing and so am I. Writing down three things I '
          'want to welcome this season.',
      'created_at': '2026-09-21T08:15:00',
    },
    {
      'id': '5',
      'title': 'Quiet Morning',
      'body':
          'Tea, rain and no notifications. I want more mornings like this '
          'one, unhurried and kind.',
      'created_at': '2026-09-04T07:40:00',
    },
    {
      'id': '6',
      'title': 'Under The Full Moon',
      'body':
          'Released old worries on paper tonight. It felt lighter to let '
          'them go than to hold on.',
      'created_at': '2026-11-05T21:10:00',
    },
    {
      'id': '7',
      'title': 'Grateful For Today',
      'body':
          'A long call with an old friend reminded me how far we have '
          'both come since school.',
      'created_at': '2026-08-17T20:05:00',
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> fetchEntries() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_rows);
  }

  @override
  Future<Map<String, dynamic>> insertEntry(Map<String, dynamic> entry) async {
    await Future<void>.delayed(latency);
    final row = {...entry, 'id': '${_nextId++}'};
    _rows.add(row);
    return row;
  }
}
