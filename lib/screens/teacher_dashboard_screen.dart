import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class TeacherDashboardScreen extends StatefulWidget {
  final String teacherName;
  final bool isInstitution;
  const TeacherDashboardScreen({super.key, this.teacherName = 'Professor', this.isInstitution = false});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: widget.isInstitution ? 5 : 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.isInstitution
        ? ['Overview', 'Students', 'Teachers', 'Labs', 'Research']
        : ['Dashboard', 'Students', 'Assignments', 'Field Reports'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _TeacherHeader(name: widget.teacherName, isInstitution: widget.isInstitution),
            _TeacherStatRow(isInstitution: widget.isInstitution),
            TabBar(
              controller: _tab,
              labelColor: AppColors.primaryGreen,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primaryGreen,
              isScrollable: widget.isInstitution,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              tabs: tabs.map((t) => Tab(text: t)).toList(),
            ),
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: widget.isInstitution
                    ? [_InstOverviewTab(), _StudentsListTab(), _TeachersListTab(), _LabsTab(), _ResearchTab()]
                    : [_TeacherDashTab(), _StudentsListTab(), _AssignmentsTab(), _FieldReportsTab()],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppColors.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          widget.isInstitution ? 'New Announcement' : 'New Assignment',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ── HEADER ───────────────────────────────────────────────────────────────────
class _TeacherHeader extends StatelessWidget {
  final String name;
  final bool isInstitution;
  const _TeacherHeader({required this.name, required this.isInstitution});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isInstitution ? [const Color(0xFF7C3AED), const Color(0xFFA855F7)] : [const Color(0xFF047857), AppColors.primaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 50, width: 50,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(15)),
            child: Icon(isInstitution ? Icons.account_balance_rounded : Icons.person_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                Text(isInstitution ? 'Institution Dashboard' : 'Faculty / Teacher Dashboard',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                const Text('Punjab Agricultural University', style: TextStyle(color: Colors.white60, fontSize: 11)),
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
    );
  }
}

class _TeacherStatRow extends StatelessWidget {
  final bool isInstitution;
  const _TeacherStatRow({required this.isInstitution});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: isInstitution
            ? const [
                _TStatCell('420', 'Students', Color(0xFF7C3AED)),
                _TDiv(),
                _TStatCell('28', 'Faculty', Color(0xFF047857)),
                _TDiv(),
                _TStatCell('12', 'Labs', Color(0xFF1D4ED8)),
                _TDiv(),
                _TStatCell('6', 'Projects', Color(0xFFD97706)),
              ]
            : const [
                _TStatCell('62', 'Students', Color(0xFF047857)),
                _TDiv(),
                _TStatCell('8', 'Assignments', Color(0xFF1D4ED8)),
                _TDiv(),
                _TStatCell('15', 'Reports', Color(0xFFD97706)),
                _TDiv(),
                _TStatCell('3', 'Visits', Color(0xFF7C3AED)),
              ],
      ),
    );
  }
}

class _TStatCell extends StatelessWidget {
  final String value, label;
  final Color color;
  const _TStatCell(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
        ],
      );
}

class _TDiv extends StatelessWidget {
  const _TDiv();
  @override
  Widget build(BuildContext context) => Container(height: 28, width: 1, color: AppColors.border);
}

// ── TEACHER DASHBOARD TAB ─────────────────────────────────────────────────────
class _TeacherDashTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TSec('Pending Reviews', Icons.rate_review_rounded),
          const SizedBox(height: 10),
          ..._pendingReviews.map((r) => _ReviewCard(r: r)),
          const SizedBox(height: 16),
          _TSec('Upcoming Field Visits', Icons.nature_people_rounded),
          const SizedBox(height: 10),
          ..._teacherVisits.map((v) => _TVisitCard(v: v)),
        ],
      ),
    );
  }
}

// ── STUDENTS LIST ─────────────────────────────────────────────────────────────
class _StudentsListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _studentList.length,
      itemBuilder: (_, i) => _StudentRow(s: _studentList[i]),
    );
  }
}

class _StudentRow extends StatelessWidget {
  final _Stud s;
  const _StudentRow({required this.s});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border), boxShadow: [AppColors.shadowSm],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.lightGreen,
              radius: 20,
              child: Text(s.name[0], style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryGreen)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  Text('Sem ${s.sem} · ${s.rollNo}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: s.practiceOk ? AppColors.lightGreen : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                s.practiceOk ? 'Practice OK' : 'Needs Attention',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: s.practiceOk ? AppColors.primaryGreen : const Color(0xFFD97706)),
              ),
            ),
          ],
        ),
      );
}

// ── ASSIGNMENTS TAB ───────────────────────────────────────────────────────────
class _AssignmentsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _TSec('Active Assignments', Icons.assignment_rounded),
          const SizedBox(height: 10),
          ..._teacherAssignments.map((a) => _AssignCard(a: a)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Create New Assignment', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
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

class _AssignCard extends StatelessWidget {
  final _TAssign a;
  const _AssignCard({required this.a});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text('Due: ${a.due}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                const SizedBox(width: 10),
                Text('${a.submitted}/${a.total} submitted', style: const TextStyle(fontSize: 11, color: AppColors.primaryGreen, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: a.submitted / a.total,
              backgroundColor: const Color(0xFFE5EDE7),
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGreen),
              minHeight: 5,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      );
}

// ── FIELD REPORTS TAB ────────────────────────────────────────────────────────
class _FieldReportsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _TSec('Student Reports to Review', Icons.rate_review_rounded),
          const SizedBox(height: 10),
          ..._pendingReviews.map((r) => _ReviewCard(r: r)),
        ],
      );
}

class _ReviewCard extends StatelessWidget {
  final _Review r;
  const _ReviewCard({required this.r});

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
            CircleAvatar(
              backgroundColor: AppColors.lightGreen, radius: 22,
              child: Text(r.student[0], style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryGreen, fontSize: 16)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.student, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(r.title, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  const SizedBox(height: 2),
                  Text('Submitted: ${r.date}', style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(8)),
                child: const Text('Review', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );
}

class _TVisitCard extends StatelessWidget {
  final _TVisit v;
  const _TVisitCard({required this.v});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.tour_rounded, color: Color(0xFF047857), size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.farm, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  Text('${v.date} · ${v.students} students', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFF047857), borderRadius: BorderRadius.circular(8)),
              child: const Text('Scheduled', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
}

// ── INSTITUTION TABS ─────────────────────────────────────────────────────────
class _InstOverviewTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TSec('Departments', Icons.account_tree_rounded),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _DeptChip('🌾 Agronomy'),
            _DeptChip('🌱 Plant Science'),
            _DeptChip('🐄 Animal Science'),
            _DeptChip('🌍 Soil Science'),
            _DeptChip('💧 Agricultural Engineering'),
            _DeptChip('📊 Agri Economics'),
          ]),
          const SizedBox(height: 20),
          _TSec('Partner Farms', Icons.handshake_rounded),
          const SizedBox(height: 10),
          ..._partnerFarms.map((f) => _FarmPartnerCard(f: f)),
          const SizedBox(height: 20),
          _TSec('Active Internships', Icons.work_outline_rounded),
          const SizedBox(height: 10),
          ..._internships.map((i) => _InternshipCard(i: i)),
        ],
      ),
    );
  }
}

class _DeptChip extends StatelessWidget {
  final String label;
  const _DeptChip(this.label);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.lightGreen,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
      );
}

class _FarmPartnerCard extends StatelessWidget {
  final _FarmPartner f;
  const _FarmPartnerCard({required this.f});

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
            const Icon(Icons.agriculture_rounded, color: AppColors.primaryGreen, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                Text('${f.location} · ${f.area}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ],
            )),
            Text(f.type, style: const TextStyle(fontSize: 11, color: AppColors.primaryGreen, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _InternshipCard extends StatelessWidget {
  final _Intern i;
  const _InternshipCard({required this.i});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDDD6FE)),
        ),
        child: Row(
          children: [
            const Icon(Icons.work_outline_rounded, color: Color(0xFF7C3AED), size: 20),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(i.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                Text('${i.company} · ${i.students} students', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ],
            )),
            Text(i.duration, style: const TextStyle(fontSize: 11, color: Color(0xFF7C3AED), fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _TeachersListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _teacherList.length,
        itemBuilder: (_, i) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: const Color(0xFFF5F3FF), radius: 20,
                  child: Text(_teacherList[i].name[0], style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF7C3AED)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_teacherList[i].name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                Text(_teacherList[i].dept, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ])),
              Text(_teacherList[i].title, style: const TextStyle(fontSize: 11, color: Color(0xFF7C3AED), fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}

class _LabsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        _TSec('Research Labs', Icons.biotech_rounded),
        const SizedBox(height: 10),
        ..._labs.map((l) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                Container(height: 44, width: 44, decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.science_rounded, color: Color(0xFF1D4ED8), size: 22)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  Text(l.desc, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ])),
                Text(l.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: l.status == 'Active' ? AppColors.primaryGreen : const Color(0xFFD97706))),
              ]),
            )),
      ]);
}

class _ResearchTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        _TSec('Active Research Programs', Icons.biotech_rounded),
        const SizedBox(height: 10),
        ..._researchPrograms.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                const SizedBox(height: 4),
                Text(r.pi, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: r.progress, backgroundColor: const Color(0xFFE5EDE7), valueColor: const AlwaysStoppedAnimation(AppColors.primaryGreen), minHeight: 5, borderRadius: BorderRadius.circular(3)),
                const SizedBox(height: 4),
                Text('${(r.progress * 100).toInt()}% · ${r.duration}', style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
              ]),
            )),
      ]);
}

class _TSec extends StatelessWidget {
  final String text;
  final IconData icon;
  const _TSec(this.text, this.icon);

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppColors.primaryGreen, size: 18),
        const SizedBox(width: 8),
        Text(text, style: AppTextStyles.headingSm),
      ]);
}

// ── DATA ──────────────────────────────────────────────────────────────────────
class _Stud { final String name, rollNo; final int sem; final bool practiceOk; const _Stud(this.name, this.rollNo, this.sem, this.practiceOk); }
class _Review { final String student, title, date; const _Review(this.student, this.title, this.date); }
class _TVisit { final String farm, date; final int students; const _TVisit(this.farm, this.date, this.students); }
class _TAssign { final String title, due; final int submitted, total; const _TAssign(this.title, this.due, this.submitted, this.total); }
class _FarmPartner { final String name, location, area, type; const _FarmPartner(this.name, this.location, this.area, this.type); }
class _Intern { final String title, company, duration; final int students; const _Intern(this.title, this.company, this.duration, this.students); }
class _Teacher { final String name, dept, title; const _Teacher(this.name, this.dept, this.title); }
class _Lab { final String name, desc, status; const _Lab(this.name, this.desc, this.status); }
class _Research { final String title, pi, duration; final double progress; const _Research(this.title, this.pi, this.duration, this.progress); }

const _studentList = [
  _Stud('Arjun Sharma', 'PAU-5001', 5, true),
  _Stud('Priya Kaur', 'PAU-5002', 5, true),
  _Stud('Ravi Singh', 'PAU-5003', 5, false),
  _Stud('Simran Bhatia', 'PAU-5004', 5, true),
  _Stud('Mandeep Gill', 'PAU-5005', 5, false),
];

const _pendingReviews = [
  _Review('Arjun Sharma', 'Crop Observation – Plot 7B', 'Oct 2'),
  _Review('Priya Kaur', 'Soil pH Analysis Report', 'Oct 3'),
  _Review('Simran Bhatia', 'Irrigation Efficiency Study', 'Oct 4'),
];

const _teacherVisits = [
  _TVisit('Kisan Demo Farm - Plot 7B', 'Oct 15, 2026', 12),
  _TVisit('Research Station, Fatehgarh', 'Oct 22, 2026', 8),
];

const _teacherAssignments = [
  _TAssign('Crop Disease Identification Lab', 'Oct 8, 2026', 38, 62),
  _TAssign('Soil Nutrient Analysis Report', 'Oct 12, 2026', 25, 62),
  _TAssign('Irrigation System Design', 'Oct 20, 2026', 10, 62),
];

const _partnerFarms = [
  _FarmPartner('Kisan Demo Farm', 'Ludhiana', '12 acres', 'Research'),
  _FarmPartner('Organic Research Station', 'Fatehgarh', '8 acres', 'Field Practice'),
  _FarmPartner('Punjab Seed Farm', 'Patiala', '20 acres', 'Internship'),
];

const _internships = [
  _Intern('Crop Technology Internship', 'Punjab Agro Corp', '3 months', 15),
  _Intern('Precision Farming Program', 'Mahindra Agri', '2 months', 8),
];

const _teacherList = [
  _Teacher('Dr. Harpreet Singh', 'Agronomy', 'Professor'),
  _Teacher('Dr. Maninder Kaur', 'Soil Science', 'Associate Prof.'),
  _Teacher('Prof. Amarjit Pal', 'Plant Pathology', 'Assistant Prof.'),
  _Teacher('Dr. Sunita Rao', 'Agri Economics', 'Professor'),
];

const _labs = [
  _Lab('Crop Biotechnology Lab', 'Plant tissue culture & genetic research', 'Active'),
  _Lab('Soil Analysis Lab', 'Soil pH, NPK & microbial studies', 'Active'),
  _Lab('Pest Management Lab', 'Entomology & pesticide research', 'Active'),
  _Lab('Precision Agri Lab', 'Remote sensing & drone analytics', 'Maintenance'),
];

const _researchPrograms = [
  _Research('Effect of Nano-fertilizers on Crop Yield', 'Dr. H. Singh', '2 years', 0.55),
  _Research('Climate-Resilient Wheat Varieties', 'Dr. M. Kaur', '3 years', 0.30),
  _Research('Integrated Pest Management Systems', 'Prof. A. Pal', '1.5 years', 0.70),
];

// _researchPrograms referenced above
