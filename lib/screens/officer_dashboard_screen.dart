import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'schemes_screen.dart';

class OfficerDashboardScreen extends StatefulWidget {
  final String officerName;
  const OfficerDashboardScreen({super.key, this.officerName = 'Agriculture Officer'});

  @override
  State<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends State<OfficerDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _go(Widget s) => Navigator.push(context, MaterialPageRoute(builder: (_) => s));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _OfficerHeader(name: widget.officerName),
            _OfficerStatRow(),
            TabBar(
              controller: _tab,
              labelColor: AppColors.primaryGreen,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primaryGreen,
              isScrollable: true,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Cases'),
                Tab(text: 'Field Visits'),
                Tab(text: 'Schemes'),
                Tab(text: 'Reports'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _OverviewTab(onSchemes: () => _go(const SchemesScreen())),
                  _CasesTab(),
                  _FieldVisitsTab(),
                  _SchemesTab(onSchemesScreen: () => _go(const SchemesScreen())),
                  _ReportsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewCaseSheet(context),
        backgroundColor: AppColors.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Case', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  void _showNewCaseSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NewCaseSheet(),
    );
  }
}

// ── HEADER ───────────────────────────────────────────────────────────────────
class _OfficerHeader extends StatelessWidget {
  final String name;
  const _OfficerHeader({required this.name});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E3A5F), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 48, width: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const Text('Agriculture Department Officer', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                height: 38, width: 38,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(11)),
                child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 12, color: Colors.white60),
              const SizedBox(width: 4),
              const Text('Punjab Agriculture Department · Block Level', style: TextStyle(color: Colors.white60, fontSize: 11)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('OFFICER ID: AGO-2241', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── STATS ─────────────────────────────────────────────────────────────────────
class _OfficerStatRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border), boxShadow: [AppColors.shadowSm],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _OStatCell('24', 'Open Cases', Color(0xFF2563EB)),
          _ODiv(),
          _OStatCell('8', 'Field Visits', AppColors.primaryGreen),
          _ODiv(),
          _OStatCell('5', 'Alerts', Color(0xFFDC2626)),
          _ODiv(),
          _OStatCell('142', 'Farmers', Color(0xFF7C3AED)),
        ],
      ),
    );
  }
}

class _OStatCell extends StatelessWidget {
  final String value, label;
  final Color color;
  const _OStatCell(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
        ],
      );
}

class _ODiv extends StatelessWidget {
  const _ODiv();
  @override
  Widget build(BuildContext context) => Container(height: 28, width: 1, color: AppColors.border);
}

// ── OVERVIEW TAB ─────────────────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final VoidCallback onSchemes;
  const _OverviewTab({required this.onSchemes});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OSec('Regional Alerts', Icons.warning_amber_rounded),
          const SizedBox(height: 10),
          ..._alerts.map((a) => _AlertCard(alert: a)),
          const SizedBox(height: 20),
          _OSec('Recent Cases', Icons.folder_open_rounded),
          const SizedBox(height: 10),
          ..._cases.take(3).map((c) => _CaseCard(c: c)),
          const SizedBox(height: 20),
          _OSec('Upcoming Field Visits', Icons.tour_rounded),
          const SizedBox(height: 10),
          ..._officerVisits.take(2).map((v) => _OfficerVisitCard(v: v)),
          const SizedBox(height: 20),
          _OSec('Schemes to Monitor', Icons.account_balance_rounded),
          const SizedBox(height: 10),
          ..._monitoredSchemes.map((s) => _SchemeMonitorCard(s: s, onTap: onSchemes)),
        ],
      ),
    );
  }
}

// ── CASES TAB ────────────────────────────────────────────────────────────────
class _CasesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final statuses = ['All', 'New', 'Under Review', 'Field Visit', 'Consultation', 'Resolved'];
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            scrollDirection: Axis.horizontal,
            itemCount: statuses.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: i == 0 ? AppColors.primaryGreen : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(statuses[i],
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: i == 0 ? Colors.white : AppColors.textDark)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _cases.length,
            itemBuilder: (_, i) => _CaseCard(c: _cases[i]),
          ),
        ),
      ],
    );
  }
}

class _CaseCard extends StatelessWidget {
  final _Case c;
  const _CaseCard({required this.c});

  @override
  Widget build(BuildContext context) {
    final statusColorMap = {
      'New': (const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
      'Under Review': (const Color(0xFFD97706), const Color(0xFFFFFBEB)),
      'Field Visit': (const Color(0xFF7C3AED), const Color(0xFFF5F3FF)),
      'Expert Consultation': (AppColors.primaryGreen, AppColors.lightGreen),
      'Resolved': (const Color(0xFF047857), const Color(0xFFECFDF5)),
    };
    final colors = statusColorMap[c.status] ?? (AppColors.textGrey, const Color(0xFFF3F4F6));

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border), boxShadow: [AppColors.shadowSm],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(6)),
                child: Text(c.id, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF2563EB))),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: colors.$2, borderRadius: BorderRadius.circular(8)),
                child: Text(c.status, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.$1)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(c.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.person_rounded, size: 12, color: AppColors.textGrey),
              const SizedBox(width: 4),
              Text(c.farmer, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              const SizedBox(width: 12),
              const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textGrey),
              const SizedBox(width: 4),
              Text(c.location, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
            ],
          ),
          const SizedBox(height: 8),
          Text(c.description, style: const TextStyle(fontSize: 12, color: AppColors.textGrey, height: 1.4)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(8)),
                    child: const Center(child: Text('View Details', style: TextStyle(color: AppColors.primaryGreen, fontSize: 12, fontWeight: FontWeight.w700))),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(8)),
                    child: const Center(child: Text('Update Status', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── FIELD VISITS TAB ──────────────────────────────────────────────────────────
class _FieldVisitsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _OSec('Scheduled Visits', Icons.calendar_today_rounded),
        const SizedBox(height: 10),
        ..._officerVisits.map((v) => _OfficerVisitCard(v: v)),
        const SizedBox(height: 20),
        _OSec('Past Field Visits', Icons.history_rounded),
        const SizedBox(height: 10),
        ..._pastVisits.map((v) => _PastVisitCard(v: v)),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_location_alt_rounded, color: Colors.white),
            label: const Text('Schedule New Field Visit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfficerVisitCard extends StatelessWidget {
  final _OVisit v;
  const _OfficerVisitCard({required this.v});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Row(
          children: [
            Container(
              height: 44, width: 44,
              decoration: BoxDecoration(color: const Color(0xFF2563EB).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.tour_rounded, color: Color(0xFF2563EB), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.location, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text('${v.date} · ${v.purpose}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  const SizedBox(height: 2),
                  Text('Farmer: ${v.farmer}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFF2563EB), borderRadius: BorderRadius.circular(8)),
              child: const Text('Scheduled', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
}

class _PastVisitCard extends StatelessWidget {
  final _PVisit v;
  const _PastVisitCard({required this.v});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.primaryGreen, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.location, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
              Text('${v.date} · ${v.outcome}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
            ])),
            const Icon(Icons.chevron_right_rounded, color: AppColors.primaryGreen, size: 20),
          ],
        ),
      );
}

// ── SCHEMES TAB ───────────────────────────────────────────────────────────────
class _SchemesTab extends StatelessWidget {
  final VoidCallback onSchemesScreen;
  const _SchemesTab({required this.onSchemesScreen});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _OSec('Monitored Schemes', Icons.account_balance_rounded),
        const SizedBox(height: 10),
        ..._monitoredSchemes.map((s) => _SchemeMonitorCard(s: s, onTap: onSchemesScreen)),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onSchemesScreen,
            icon: const Icon(Icons.open_in_new_rounded, color: AppColors.primaryGreen),
            label: const Text('View All Schemes', style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primaryGreen),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }
}

class _SchemeMonitorCard extends StatelessWidget {
  final _SchemeM s;
  final VoidCallback onTap;
  const _SchemeMonitorCard({required this.s, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border), boxShadow: [AppColors.shadowSm],
          ),
          child: Row(
            children: [
              Container(
                height: 42, width: 42,
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.account_balance_rounded, color: Color(0xFF1D4ED8), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                    const SizedBox(height: 2),
                    Text('${s.beneficiaries} beneficiaries · ${s.disbursed}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(8)),
                child: Text(s.status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryGreen)),
              ),
            ],
          ),
        ),
      );
}

// ── REPORTS TAB ───────────────────────────────────────────────────────────────
class _ReportsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _OSec('My Reports', Icons.summarize_rounded),
        const SizedBox(height: 10),
        ..._officerReports.map((r) => _ReportCard(r: r)),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text('Generate New Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  final _OReport r;
  const _ReportCard({required this.r});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              height: 44, width: 44,
              decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.description_rounded, color: AppColors.primaryGreen, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text('${r.date} · ${r.type}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: r.submitted ? AppColors.lightGreen : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(r.submitted ? 'Submitted' : 'Draft',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: r.submitted ? AppColors.primaryGreen : const Color(0xFFD97706))),
            ),
          ],
        ),
      );
}

// ── ALERT CARD ────────────────────────────────────────────────────────────────
class _AlertCard extends StatelessWidget {
  final _Alert alert;
  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: alert.level == 'High' ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: alert.level == 'High' ? const Color(0xFFFECACA) : const Color(0xFFFDE68A)),
        ),
        child: Row(
          children: [
            Icon(
              alert.level == 'High' ? Icons.warning_rounded : Icons.info_rounded,
              color: alert.level == 'High' ? AppColors.errorIcon : const Color(0xFFD97706),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(alert.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(alert.desc, style: const TextStyle(fontSize: 11, color: AppColors.textGrey, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: alert.level == 'High' ? AppColors.errorBg : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: alert.level == 'High' ? AppColors.errorBorder : const Color(0xFFFDE68A)),
              ),
              child: Text(alert.level,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: alert.level == 'High' ? AppColors.errorIcon : const Color(0xFFD97706))),
            ),
          ],
        ),
      );
}

// ── NEW CASE SHEET ────────────────────────────────────────────────────────────
class _NewCaseSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Open New Support Case', style: AppTextStyles.headingMd),
          const SizedBox(height: 16),
          const TextField(decoration: InputDecoration(labelText: "Farmer Name / ID", border: OutlineInputBorder())),
          const SizedBox(height: 12),
          const TextField(decoration: InputDecoration(labelText: 'Issue Title', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          const TextField(maxLines: 3, decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Create Case', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _OSec extends StatelessWidget {
  final String text;
  final IconData icon;
  const _OSec(this.text, this.icon);

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppColors.primaryGreen, size: 18),
        const SizedBox(width: 8),
        Text(text, style: AppTextStyles.headingSm),
      ]);
}

// ── DATA ──────────────────────────────────────────────────────────────────────
class _Case { final String id, title, farmer, location, description, status; const _Case(this.id, this.title, this.farmer, this.location, this.description, this.status); }
class _Alert { final String title, desc, level; const _Alert(this.title, this.desc, this.level); }
class _OVisit { final String location, date, purpose, farmer; const _OVisit(this.location, this.date, this.purpose, this.farmer); }
class _PVisit { final String location, date, outcome; const _PVisit(this.location, this.date, this.outcome); }
class _SchemeM { final String name, status, disbursed; final int beneficiaries; const _SchemeM(this.name, this.status, this.disbursed, this.beneficiaries); }
class _OReport { final String title, date, type; final bool submitted; const _OReport(this.title, this.date, this.type, this.submitted); }

const _cases = [
  _Case('#CS-1041', 'Wheat Leaf Rust Infestation', 'Rajan Singh', 'Ludhiana', 'Farmer reports severe leaf rust on wheat. Requesting field verification and spray advisory.', 'New'),
  _Case('#CS-1040', 'Irrigation Canal Blockage', 'Gurpreet Kaur', 'Moga', 'Canal water supply disrupted for 3 days. Crops at risk of water stress.', 'Under Review'),
  _Case('#CS-1039', 'PM-Kisan Installment Pending', 'Harjit Sidhu', 'Patiala', 'Farmer has not received PM-Kisan 16th installment despite valid KYC.', 'Expert Consultation'),
  _Case('#CS-1038', 'Crop Insurance Claim', 'Maninder Bhatia', 'Fatehgarh', 'Hailstorm damaged 60% of wheat crop. Insurance claim filed but no response.', 'Resolved'),
];

const _alerts = [
  _Alert('Fall Armyworm Alert', 'High incidence reported in maize growing regions. Immediate field survey recommended.', 'High'),
  _Alert('Delayed Monsoon Withdrawal', 'Extended rainfall may delay Rabi sowing. Advise farmers on revised schedule.', 'Medium'),
  _Alert('Fertilizer Stock Advisory', 'DAP shortfall expected in Oct. Coordinate with dealers for advance procurement.', 'Medium'),
];

const _officerVisits = [
  _OVisit('Village Alamgir, Ludhiana', 'Oct 10, 2026', 'Leaf Rust Verification', 'Rajan Singh'),
  _OVisit('Block Sahnewal, Ludhiana', 'Oct 14, 2026', 'PM-Kisan Beneficiary Survey', 'Multiple Farmers'),
];

const _pastVisits = [
  _PVisit('Village Khanna, Ludhiana', 'Sep 28, 2026', 'Armyworm spray advisory given'),
  _PVisit('Block Machiwara', 'Sep 20, 2026', 'Soil health card distributed'),
];

const _monitoredSchemes = [
  _SchemeM('PM-Kisan Samman Nidhi', 'Active', '₹12.4 Cr disbursed', 248),
  _SchemeM('PMFBY Crop Insurance', 'Active', '₹3.2 Cr covered', 96),
  _SchemeM('Soil Health Card Scheme', 'Active', '420 cards issued', 420),
];

const _officerReports = [
  _OReport('Monthly Field Activity Report – Sep 2026', 'Oct 1, 2026', 'Monthly', true),
  _OReport('Fall Armyworm Survey Report', 'Sep 25, 2026', 'Special', true),
  _OReport('PM-Kisan Verification Report', 'Oct 5, 2026', 'Compliance', false),
];
