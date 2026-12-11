import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

const _green = Color(0xFF2B806D);
const _ink = Color(0xFF283238);
const _muted = Color(0xFF849198);
const _line = Color(0xFFE9EEEB);
const _canvas = Color(0xFFF7F9F8);

void main() {
  runApp(const WellnestApp());
}

class WellnestApp extends StatelessWidget {
  const WellnestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wellnest — Your health, in one place',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: _canvas,
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: _ink,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const WellnestHome(),
    );
  }
}

class Appointment {
  const Appointment({
    required this.provider,
    required this.specialty,
    required this.date,
    required this.time,
  });

  final String provider;
  final String specialty;
  final String date;
  final String time;
}

class HealthDocument {
  const HealthDocument({
    required this.name,
    required this.kind,
    required this.date,
    required this.summary,
  });

  final String name;
  final String kind;
  final String date;
  final String summary;
}

class ChatMessage {
  const ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

const _sampleAppointments = <Appointment>[
  Appointment(
    provider: 'Dr. Maya Patel',
    specialty: 'Primary care',
    date: 'Example date',
    time: 'Example time',
  ),
  Appointment(
    provider: 'Dr. James Wilson',
    specialty: 'Cardiology',
    date: 'Example date',
    time: 'Example time',
  ),
];

const _sampleDocuments = <HealthDocument>[
  HealthDocument(
    name: 'Annual checkup results',
    kind: 'Lab results',
    date: 'Sample record',
    summary: 'This is a sample record. Add a text file to preview a short local excerpt.',
  ),
  HealthDocument(
    name: 'Prescription — Vitamin D',
    kind: 'Prescription',
    date: 'Sample record',
    summary: 'Sample prescription record. Confirm medication instructions with your care team.',
  ),
  HealthDocument(
    name: 'Cardiology visit notes',
    kind: 'Visit summary',
    date: 'Sample record',
    summary: 'Sample visit record. This demo does not contain medical advice.',
  ),
];

const _welcomeMessage =
    'Hi Alex! I’m your health organization companion. I can help you prepare '
    'for appointments and organize questions for your care team. I’m not a '
    'doctor and can’t provide diagnosis or treatment.';

class WellnestHome extends StatefulWidget {
  const WellnestHome({super.key});

  @override
  State<WellnestHome> createState() => _WellnestHomeState();
}

class _WellnestHomeState extends State<WellnestHome> {
  final _appointments = List<Appointment>.of(_sampleAppointments);
  final _documents = List<HealthDocument>.of(_sampleDocuments);
  final _messages = <ChatMessage>[
    const ChatMessage(text: _welcomeMessage, isUser: false),
  ];
  final _messageController = TextEditingController();
  final _speech = SpeechToText();
  final _tts = FlutterTts();

  int _selectedPage = 0;
  bool _isListening = false;

  static const _pageTitles = [
    'Overview',
    'My health',
    'Documents',
    'Appointments',
    'AI assistant',
    'Privacy & security',
  ];

  static const _navigation = [
    (label: 'Overview', icon: Icons.grid_view_rounded),
    (label: 'My health', icon: Icons.favorite_border_rounded),
    (label: 'Documents', icon: Icons.description_outlined),
    (label: 'Appointments', icon: Icons.calendar_month_outlined),
    (label: 'AI assistant', icon: Icons.auto_awesome_outlined),
    (label: 'Privacy & security', icon: Icons.lock_outline_rounded),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      if (wide) _buildSidebar(),
                      Expanded(
                        child: Column(
                          children: [
                            _buildTopBar(wide),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, pageConstraints) {
                                  final horizontalPadding =
                                      pageConstraints.maxWidth < 560
                                      ? 16.0
                                      : pageConstraints.maxWidth < 900
                                      ? 24.0
                                      : 38.0;
                                  return SingleChildScrollView(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: horizontalPadding,
                                      vertical: 28,
                                    ),
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 1120,
                                        ),
                                        child: _buildPage(
                                          pageConstraints.maxWidth -
                                              horizontalPadding * 2,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!wide) _buildCompactNavigation(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 248,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: _line)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 16, 36),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F4EF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.favorite, color: _green, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'wellnest',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const Text(
                    '.',
                    style: TextStyle(
                      color: _green,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 0, 11),
              child: Text(
                'YOUR SPACE',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            for (var index = 0; index < _navigation.length; index++)
              _navigationButton(index, extended: true),
            const SizedBox(height: 24),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAF8),
                border: Border.all(color: _line),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: _green, size: 20),
                  SizedBox(height: 10),
                  Text(
                    'Your health, your control',
                    style: TextStyle(
                      color: Color(0xFF47574F),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Demo entries stay in this app session.',
                    style: TextStyle(color: _muted, fontSize: 10, height: 1.5),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _line),
            Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: const Color(0xFFE8DDCE),
                    child: Text(
                      'AM',
                      style: TextStyle(
                        color: Colors.brown.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alex Morgan',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Demo account',
                          style: TextStyle(color: _muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.more_horiz, color: _muted, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navigationButton(int index, {required bool extended}) {
    final selected = _selectedPage == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: selected ? const Color(0xFFEDF6F2) : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: () => setState(() => _selectedPage = index),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: extended ? 11 : 9,
              vertical: 11,
            ),
            child: Row(
              children: [
                Icon(
                  _navigation[index].icon,
                  color: selected ? _green : const Color(0xFF74818A),
                  size: 19,
                ),
                if (extended) ...[
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      _navigation[index].label,
                      style: TextStyle(
                        color: selected ? _green : const Color(0xFF74818A),
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (index == 4)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F0E8),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: _green,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactNavigation() {
    return Container(
      height: 68,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _line)),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: _navigation.length,
        itemBuilder: (context, index) {
          final selected = index == _selectedPage;
          return SizedBox(
            width: 86,
            child: InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: () => setState(() => _selectedPage = index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _navigation[index].icon,
                    color: selected ? _green : _muted,
                    size: 19,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _navigation[index].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? _green : _muted,
                      fontSize: 9,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopBar(bool wide) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: wide ? 38 : 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          Text(
            'Workspace',
            style: TextStyle(color: _muted, fontSize: wide ? 12 : 10),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.chevron_right,
              color: Color(0xFFB7C0C3),
              size: 16,
            ),
          ),
          Text(
            _pageTitles[_selectedPage],
            style: const TextStyle(
              color: Color(0xFF47545C),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          if (wide)
            SizedBox(
              width: 220,
              height: 36,
              child: TextField(
                readOnly: true,
                onTap: () =>
                    _showNotice('Search is not connected in this demo.'),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, size: 17),
                  hintText: 'Search anything...',
                  hintStyle: const TextStyle(color: _muted, fontSize: 11),
                  filled: true,
                  fillColor: const Color(0xFFF7F9F8),
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _showNotice('You’re all caught up.'),
            icon: const Icon(Icons.notifications_none, size: 20),
            color: const Color(0xFF718087),
          ),
          const SizedBox(width: 6),
          CircleAvatar(
            radius: 15,
            backgroundColor: const Color(0xFFE8DDCE),
            child: Text(
              'AM',
              style: TextStyle(
                color: Colors.brown.shade700,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(double width) {
    return switch (_selectedPage) {
      0 => _buildOverview(width),
      1 => _buildHealthPage(),
      2 => _buildDocumentsPage(),
      3 => _buildAppointmentsPage(),
      4 => _buildAssistantPage(),
      _ => _buildPrivacyPage(),
    };
  }

  Widget _buildOverview(double width) {
    final compact = width < 620;
    final statWidth = width < 560
        ? width
        : width < 850
        ? (width - 14) / 2
        : (width - 28) / 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow('YOUR HEALTH, ALL IN ONE PLACE'),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Good morning, Alex ✳',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Your health journey, all in one calm place.',
                  style: TextStyle(
                    color: Colors.blueGrey.shade400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: _showAppointmentDialog,
              icon: const Icon(Icons.add, size: 17),
              label: const Text('Book an appointment'),
              style: _primaryButtonStyle(),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3ED),
            border: Border.all(color: const Color(0xFFE2EEE6)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                flex: compact ? 1 : 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: _green, size: 15),
                        SizedBox(width: 6),
                        Text(
                          'YOUR PERSONAL HEALTH COMPANION',
                          style: TextStyle(
                            color: _green,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          color: Color(0xFF31483E),
                          fontSize: 27,
                          height: 1.12,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Better care starts\nwith feeling ',
                          ),
                          TextSpan(
                            text: 'informed.',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Keep your health details together and feel ready for every conversation with your care team.',
                      style: TextStyle(
                        color: Color(0xFF788F83),
                        fontSize: 11,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.tonalIcon(
                      onPressed: () => setState(() => _selectedPage = 4),
                      icon: const Icon(Icons.arrow_outward, size: 15),
                      label: const Text('Meet your assistant'),
                      style: FilledButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0xFF43856E),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 24),
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD3E7D8),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFC3DDCB)),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: Color(0xFF659F7C),
                    size: 44,
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ],
          ),
        ),
        const SizedBox(height: 28),
        _sectionHeading(
          'Your health snapshot',
          'A quick look at what matters today',
          action: TextButton(
            onPressed: () => setState(() => _selectedPage = 1),
            child: const Text('View health records'),
          ),
        ),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            SizedBox(
              width: statWidth,
              child: _statCard(
                icon: Icons.favorite_border,
                label: 'HEALTH SCORE',
                value: 'Good',
                caption: 'Example overview only',
                tint: const Color(0xFFFBF0EB),
                iconColor: const Color(0xFFBF806A),
              ),
            ),
            SizedBox(
              width: statWidth,
              child: _statCard(
                icon: Icons.sentiment_satisfied_alt,
                label: 'RECENT CHECK-IN',
                value: 'Feeling well',
                caption: 'Sample check-in',
                tint: const Color(0xFFEDF2F8),
                iconColor: const Color(0xFF768DA9),
              ),
            ),
            SizedBox(
              width: statWidth,
              child: _statCard(
                icon: Icons.medication_outlined,
                label: 'MEDICATIONS',
                value: '2 active',
                caption: 'Sample medication list',
                tint: const Color(0xFFEDF5EF),
                iconColor: const Color(0xFF6B977C),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (width >= 760)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _upcomingAppointments(compact: true)),
              const SizedBox(width: 14),
              Expanded(child: _assistantCard()),
            ],
          )
        else ...[
          _upcomingAppointments(compact: true),
          const SizedBox(height: 14),
          _assistantCard(),
        ],
        const SizedBox(height: 24),
        _sectionHeading(
          'Recently added',
          'Your health documents, organized',
          action: TextButton(
            onPressed: () => setState(() => _selectedPage = 2),
            child: const Text('All documents'),
          ),
        ),
        _documentList(_documents.take(2).toList()),
        const SizedBox(height: 16),
        const _DemoFootnote(),
      ],
    );
  }

  Widget _buildHealthPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'My health',
          'Your health information, organized in one place.',
        ),
        const _NoticeCard(
          icon: Icons.shield_outlined,
          text: 'Sample data only. These example values are not real health records or medical advice.',
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _metricCard('BLOOD PRESSURE', '118 / 76', 'Example reading'),
            _metricCard('HEART RATE', '72 bpm', 'Example reading'),
            _metricCard('SLEEP', '7h 40m', 'Example average'),
          ],
        ),
        const SizedBox(height: 14),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _panelHeading(
                'Medications',
                'Example list — confirm all medication details with your clinician',
              ),
              const SizedBox(height: 8),
              const _MedicationRow(
                name: 'Vitamin D3',
                details: '1000 IU · Once daily',
                time: 'Example reminder',
              ),
              const Divider(height: 1, color: _line),
              const _MedicationRow(
                name: 'Omega-3',
                details: '1000 mg · Once daily',
                time: 'Example reminder',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _upcomingAppointments(compact: false),
        const SizedBox(height: 14),
        const _DemoFootnote(),
      ],
    );
  }

  Widget _buildDocumentsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Health documents',
          'Keep important documents easy to find and ready for your next visit.',
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          children: [
            const _NoticeCard(
              icon: Icons.lock_outline,
              text: 'Files stay in this app session. They are never uploaded.',
            ),
            FilledButton.icon(
              onPressed: _pickDocument,
              icon: const Icon(Icons.upload_file, size: 17),
              label: const Text('Add document'),
              style: _primaryButtonStyle(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _panelHeading(
                'All documents (${_documents.length})',
                'Sample records and items added this session',
              ),
              const SizedBox(height: 8),
              _documentList(_documents),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _NoticeCard(
          icon: Icons.auto_awesome_outlined,
          text: 'Text files get a short local excerpt only. This demo does not use AI or extract PDF text.',
        ),
      ],
    );
  }

  Widget _buildAppointmentsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Appointments',
          'Stay on top of your care with a clear view of what’s next.',
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          children: [
            const _NoticeCard(
              icon: Icons.calendar_month_outlined,
              text:
                  'Appointments are reminders only—not connected to a clinic.',
            ),
            FilledButton.icon(
              onPressed: _showAppointmentDialog,
              icon: const Icon(Icons.add, size: 17),
              label: const Text('Add appointment'),
              style: _primaryButtonStyle(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _upcomingAppointments(compact: false),
        const SizedBox(height: 16),
        const _DemoFootnote(),
      ],
    );
  }

  Widget _buildAssistantPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Your care companion',
          'A helpful place to prepare questions for your healthcare team.',
        ),
        const _NoticeCard(
          icon: Icons.shield_outlined,
          text: 'Supportive, not a substitute for care. This demo cannot diagnose, interpret results, or recommend treatment. For emergencies, contact local emergency services.',
        ),
        const SizedBox(height: 14),
        _panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(0xFFE0EEE4),
                      child: Icon(Icons.auto_awesome, color: _green, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Wellnest assistant',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Available for general support · Demo',
                            style: TextStyle(color: _muted, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                    const _DemoTag(),
                  ],
                ),
              ),
              const Divider(height: 1, color: _line),
              SizedBox(
                height: 320,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) =>
                      _messageBubble(_messages[index]),
                ),
              ),
              if (_messages.length == 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children:
                        [
                          'Help me prepare for my appointment',
                          'Explain a health term in simple words',
                          'What should I ask my doctor?',
                        ].map((suggestion) {
                          return ActionChip(
                            label: Text(suggestion),
                            onPressed: () {
                              _messageController.text = suggestion;
                              _sendMessage();
                            },
                            labelStyle: const TextStyle(
                              color: _green,
                              fontSize: 10,
                            ),
                            side: const BorderSide(color: _line),
                            backgroundColor: Colors.white,
                          );
                        }).toList(),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: _isListening
                          ? 'Stop voice input'
                          : 'Start voice input',
                      onPressed: _toggleVoiceInput,
                      icon: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        minLines: 1,
                        maxLines: 3,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Ask a question or prepare for a visit…',
                          hintStyle: TextStyle(color: _muted, fontSize: 11),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    IconButton.filled(
                      tooltip: 'Send message',
                      onPressed: _sendMessage,
                      icon: const Icon(Icons.send_rounded, size: 17),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Demo messages stay in app memory. Avoid entering sensitive information.',
                  style: TextStyle(color: _muted, fontSize: 9),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Privacy & security',
          'Understand what this demo does — and does not — do with your information.',
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3ED),
            border: Border.all(color: const Color(0xFFE0ECE3)),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Row(
            children: [
              Icon(Icons.shield_outlined, color: _green, size: 30),
              SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Designed for a private demo',
                      style: TextStyle(
                        color: Color(0xFF435B4C),
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'This prototype does not send health information to a server.',
                      style: TextStyle(color: Color(0xFF7E9183), fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _panel(
          child: const Column(
            children: [
              _PrivacyRow(
                title: 'Session-only information',
                text: 'Appointments, messages, and document previews live in app memory and disappear when you refresh or close the page.',
              ),
              _PrivacyRow(
                title: 'Documents are not uploaded',
                text: 'Text files are read locally for a short excerpt. PDFs are not processed. Files are not stored or transmitted.',
              ),
              _PrivacyRow(
                title: 'No sign-in or encryption layer',
                text: 'This prototype has no authentication, database, or production-grade security controls. Do not enter real patient information.',
              ),
              _PrivacyRow(
                title: 'No medical decision support',
                text: 'Assistant replies are simple demo text, not generated by a clinical AI model and not diagnosis or treatment.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _panel(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clear this session',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Restore sample appointments, documents, and chat.',
                    style: TextStyle(color: _muted, fontSize: 10),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: _clearDemoData,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Clear demo data'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFA65D4A),
                  side: const BorderSide(color: Color(0xFFF3DED8)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _DemoFootnote(),
      ],
    );
  }

  Widget _upcomingAppointments({required bool compact}) {
    return _panel(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _panelHeading(
                  'Upcoming appointments',
                  'Your next steps in care',
                ),
              ),
              IconButton(
                tooltip: 'Add appointment',
                onPressed: _showAppointmentDialog,
                icon: const Icon(Icons.add_circle_outline, color: _green),
              ),
            ],
          ),
          for (final appointment
              in compact ? _appointments.take(2) : _appointments)
            _appointmentRow(appointment),
          if (compact)
            TextButton(
              onPressed: () => setState(() => _selectedPage = 3),
              child: const Text('See all appointments'),
            ),
        ],
      ),
    );
  }

  Widget _assistantCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F0),
        border: Border.all(color: const Color(0xFFEBEEE8)),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFFE0EEE4),
            child: Icon(Icons.auto_awesome, color: _green, size: 18),
          ),
          const SizedBox(height: 13),
          const Text(
            'HERE WHEN YOU NEED IT',
            style: TextStyle(
              color: Color(0xFF73917E),
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'A little clarity\ngoes a long way.',
            style: TextStyle(
              color: Color(0xFF3F5649),
              fontSize: 22,
              height: 1.15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Questions about your health journey? Let’s get them ready for your care team.',
            style: TextStyle(
              color: Color(0xFF829288),
              fontSize: 10,
              height: 1.6,
            ),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _selectedPage = 4),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_outward, size: 14),
            label: const Text('Chat with your assistant'),
          ),
          const Text(
            'Not a substitute for professional medical advice.',
            style: TextStyle(color: _muted, fontSize: 8),
          ),
        ],
      ),
    );
  }

  Widget _documentList(List<HealthDocument> documents) {
    if (documents.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'No documents in this session yet.',
          style: TextStyle(color: _muted, fontSize: 11),
        ),
      );
    }

    return Column(
      children: documents.map((document) {
        return InkWell(
          onTap: () => _showDocument(document),
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _line)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F5F2),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: Color(0xFF759382),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF505C60),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${document.kind} · ${document.date}',
                        style: const TextStyle(color: _muted, fontSize: 9),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: _muted, size: 18),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _appointmentRow(Appointment appointment) {
    final initials = appointment.provider
        .replaceFirst(RegExp(r'^Dr\.\s*'), '')
        .split(RegExp(r'\s+'))
        .take(2)
        .map((part) => part.isEmpty ? '' : part[0].toUpperCase())
        .join();

    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFFE8F0EA),
            child: Text(
              initials,
              style: const TextStyle(
                color: _green,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.provider,
                  style: const TextStyle(
                    color: Color(0xFF4B5559),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  appointment.specialty,
                  style: const TextStyle(color: _muted, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                appointment.date,
                style: const TextStyle(
                  color: Color(0xFF59656A),
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                appointment.time,
                style: const TextStyle(color: _muted, fontSize: 8),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _messageBubble(ChatMessage message) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFFEDF5F0) : const Color(0xFFF6F8F6),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isUser ? 9 : 0),
            topRight: Radius.circular(isUser ? 0 : 9),
            bottomLeft: const Radius.circular(9),
            bottomRight: const Radius.circular(9),
          ),
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            color: Color(0xFF5D6B66),
            fontSize: 10,
            height: 1.65,
          ),
        ),
      ),
    );
  }

  Widget _pageHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eyebrow('YOUR WELLNEST SPACE'),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _eyebrow(String text) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: _green,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          text,
          style: const TextStyle(
            color: _muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _sectionHeading(String title, String subtitle, {Widget? action}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF374248),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }

  Widget _panelHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF374248),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 9)),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required String caption,
    required Color tint,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: tint,
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: _muted,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF39454A),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(caption, style: const TextStyle(color: _muted, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _metricCard(String label, String value, String caption) {
    return SizedBox(
      width: 230,
      child: _statCard(
        icon: Icons.monitor_heart_outlined,
        label: label,
        value: value,
        caption: caption,
        tint: const Color(0xFFEDF5EF),
        iconColor: _green,
      ),
    );
  }

  Widget _panel({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(17),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  ButtonStyle _primaryButtonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: _green,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    );
  }

  Future<void> _showAppointmentDialog() async {
    final formKey = GlobalKey<FormState>();
    final providerController = TextEditingController();
    final specialtyController = TextEditingController();
    DateTime? selectedDate;
    TimeOfDay? selectedTime;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('New appointment'),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: providerController,
                        decoration: const InputDecoration(
                          labelText: 'Doctor or provider',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a provider'
                            : null,
                      ),
                      TextFormField(
                        controller: specialtyController,
                        decoration: const InputDecoration(
                          labelText: 'Specialty',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a specialty'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final date = await showDatePicker(
                                  context: dialogContext,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365 * 5),
                                  ),
                                  initialDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setDialogState(() => selectedDate = date);
                                }
                              },
                              icon: const Icon(Icons.calendar_today, size: 15),
                              label: Text(
                                selectedDate == null
                                    ? 'Choose date'
                                    : MaterialLocalizations.of(dialogContext)
                                          .formatShortDate(selectedDate!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final time = await showTimePicker(
                                  context: dialogContext,
                                  initialTime: TimeOfDay.now(),
                                );
                                if (time != null) {
                                  setDialogState(() => selectedTime = time);
                                }
                              },
                              icon: const Icon(Icons.schedule, size: 15),
                              label: Text(
                                selectedTime?.format(dialogContext) ??
                                    'Choose time',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    if (selectedDate == null || selectedTime == null) {
                      _showNotice('Choose an appointment date and time.');
                      return;
                    }
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Save appointment'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) {
      providerController.dispose();
      specialtyController.dispose();
      return;
    }

    if (result == true && selectedDate != null && selectedTime != null) {
      final date = MaterialLocalizations.of(context)
          .formatShortDate(selectedDate!);
      setState(() {
        _appointments.add(
          Appointment(
            provider: providerController.text.trim(),
            specialty: specialtyController.text.trim(),
            date: date,
            time: selectedTime!.format(context),
          ),
        );
      });
      _showNotice('Appointment added to this app session.');
    }

    providerController.dispose();
    specialtyController.dispose();
  }

  Future<void> _pickDocument() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['txt', 'pdf'],
    );
    if (file == null) return;

    final size = await file.length();
    if (size == null) {
      _showNotice('We could not determine the size of this file.');
      return;
    }
    if (size > 5 * 1024 * 1024) {
      _showNotice('Choose a file smaller than 5 MB.');
      return;
    }

    final extension = file.extension?.toLowerCase();
    String summary =
        'PDF preview only. Text extraction is not available in this demo.';
    if (extension == 'txt') {
      final bytes = await file.readAsBytes();
      final text = utf8
          .decode(bytes, allowMalformed: true)
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (text.isEmpty) {
        summary = 'This text file is empty. No summary was created.';
      } else {
        final excerpt = text.length > 360 ? '${text.substring(0, 360)}…' : text;
        summary = 'Local text preview (not AI-generated): $excerpt';
      }
    }

    setState(() {
      _documents.insert(
        0,
        HealthDocument(
          name: file.name,
          kind: extension == 'pdf' ? 'PDF document' : 'Text document',
          date: 'Just now',
          summary: summary,
        ),
      );
    });
    _showNotice('Document preview added to this app session.');
  }

  void _showDocument(HealthDocument document) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              document.name,
              style: const TextStyle(
                color: _ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${document.kind} · ${document.date}',
              style: const TextStyle(color: _muted, fontSize: 10),
            ),
            const SizedBox(height: 16),
            Text(
              document.summary,
              style: const TextStyle(
                color: Color(0xFF5D6B66),
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    final prompt = _messageController.text.trim();
    if (prompt.isEmpty) return;

    final reply = _assistantReply(prompt);
    setState(() {
      _messages
        ..add(ChatMessage(text: prompt, isUser: true))
        ..add(ChatMessage(text: reply, isUser: false));
      _messageController.clear();
    });
    unawaited(_speakReply(reply));
  }

  Future<void> _speakReply(String text) async {
    await _tts.speak(text);
  }

  Future<void> _toggleVoiceInput() async {
    if (_speech.isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final available = await _speech.initialize(
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _isListening = false);
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() => _isListening = false);
          _showNotice('Voice input stopped. You can type instead.');
        }
      },
    );
    if (!available) {
      _showNotice('Voice input is not supported or permission was denied.');
      return;
    }

    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (result) {
        final recognized = result.recognizedWords;
        if (recognized.isEmpty) return;
        _messageController.text = recognized;
        _messageController.selection = TextSelection.collapsed(
          offset: _messageController.text.length,
        );
        if (result.finalResult && mounted) {
          setState(() => _isListening = false);
        }
      },
    );
  }

  String _assistantReply(String prompt) {
    final text = prompt.toLowerCase();
    if (text.contains('appointment') ||
        text.contains('prepare') ||
        text.contains('doctor')) {
      return 'A helpful starting point is to write down your main concern, '
          'when it began, any changes you have noticed, and the questions you '
          'want answered. Bring your medication list and relevant records. '
          'Your clinician can give advice tailored to you.';
    }
    if (text.contains('document') ||
        text.contains('lab') ||
        text.contains('result')) {
      return 'I can help you organize questions about a document, but I can’t '
          'interpret test results or diagnose a condition. Ask your clinician '
          'what each result means for you and whether anything needs follow-up.';
    }
    if (text.contains('symptom') ||
        text.contains('pain') ||
        text.contains('feel')) {
      return 'I’m not able to assess symptoms or determine what is causing '
          'them. If you’re concerned, contact a qualified healthcare '
          'professional. For a life-threatening emergency, contact your local '
          'emergency services now.';
    }
    return 'I can help you prepare questions for your care team and organize '
        'health information. I can’t diagnose conditions, interpret results, '
        'or recommend treatment. What would you like to prepare for your clinician?';
  }

  void _clearDemoData() {
    setState(() {
      _appointments
        ..clear()
        ..addAll(_sampleAppointments);
      _documents
        ..clear()
        ..addAll(_sampleDocuments);
      _messages
        ..clear()
        ..add(const ChatMessage(text: _welcomeMessage, isUser: false));
      _messageController.clear();
    });
    _showNotice('Demo session data cleared.');
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F6F3),
        border: Border.all(color: const Color(0xFFE6EEE8)),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _green, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF70877A),
                fontSize: 10,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicationRow extends StatelessWidget {
  const _MedicationRow({
    required this.name,
    required this.details,
    required this.time,
  });

  final String name;
  final String details;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFFF5F0E8),
            child: Icon(Icons.medication_outlined, color: _green, size: 17),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF546067),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  details,
                  style: const TextStyle(color: _muted, fontSize: 9),
                ),
              ],
            ),
          ),
          Text(time, style: const TextStyle(color: _muted, fontSize: 9)),
        ],
      ),
    );
  }
}

class _PrivacyRow extends StatelessWidget {
  const _PrivacyRow({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 13,
            backgroundColor: Color(0xFFEEF5EF),
            child: Icon(Icons.check, color: _green, size: 15),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF4E5E5C),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 9,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoTag extends StatelessWidget {
  const _DemoTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F5F1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: const Text(
        'DEMO',
        style: TextStyle(
          color: _muted,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _DemoFootnote extends StatelessWidget {
  const _DemoFootnote();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.shield_outlined, color: Color(0xFF83A28E), size: 14),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            'Demo only · Sample health information · Not for clinical use',
            style: TextStyle(color: _muted, fontSize: 9),
          ),
        ),
      ],
    );
  }
}
