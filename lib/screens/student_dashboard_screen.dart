import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'education_screen.dart';

class StudentDashboardScreen extends StatefulWidget {
  final String studentName;
  const StudentDashboardScreen({super.key, this.studentName = 'Student'});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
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
            _StudentHeader(name: widget.studentName),
            _ProgressBar(),
            TabBar(
              controller: _tab,
              labelColor: AppColors.primaryGreen,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primaryGreen,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              tabs: const [
                Tab(text: 'Dashboard'),
                Tab(text: 'Courses'),
                Tab(text: 'Field Practice'),
                Tab(text: 'Projects'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _StudentDashTab(onEducation: () => _go(const EducationScreen())),
                  _CoursesTab(onEducation: () => _go(const EducationScreen())),
                  _FieldPracticeTab(),
                  _ProjectsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── HEADER ───────────────────────────────────────────────────────────────────
class _StudentHeader extends StatelessWidget {
  final String name;
  const _StudentHeader({required this.name});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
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
                height: 44, width: 44,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const Text('Agriculture Student', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Semester 5', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Punjab Agricultural University', style: TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _StudStat('4/6', 'Courses'),
          _SDivider(),
          _StudStat('3/5', 'Field Visits'),
          _SDivider(),
          _StudStat('7', 'Assignments'),
          _SDivider(),
          _StudStat('2', 'Certificates'),
        ],
      ),
    );
  }
}

class _StudStat extends StatelessWidget {
  final String value, label;
  const _StudStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8))),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
        ],
      );
}

class _SDivider extends StatelessWidget {
  const _SDivider();
  @override
  Widget build(BuildContext context) => Container(height: 28, width: 1, color: AppColors.border);
}

// ── DASHBOARD TAB ─────────────────────────────────────────────────────────────
class _StudentDashTab extends StatelessWidget {
  final VoidCallback onEducation;
  const _StudentDashTab({required this.onEducation});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StuSectionTitle('Current Courses', Icons.menu_book_rounded),
          const SizedBox(height: 10),
          ..._courses.take(2).map((c) => _CourseCard(course: c, onTap: onEducation)),
          const SizedBox(height: 16),
          _StuSectionTitle('Upcoming Field Visits', Icons.nature_people_rounded),
          const SizedBox(height: 10),
          ..._fieldVisits.take(2).map((v) => _FieldVisitCard(visit: v)),
          const SizedBox(height: 16),
          _StuSectionTitle('Pending Assignments', Icons.assignment_rounded),
          const SizedBox(height: 10),
          ..._assignments.take(3).map((a) => _AssignmentCard(a: a)),
        ],
      ),
    );
  }
}

// ── COURSES TAB ───────────────────────────────────────────────────────────────
class _CoursesTab extends StatelessWidget {
  final VoidCallback onEducation;
  const _CoursesTab({required this.onEducation});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StuSectionTitle('My Courses', Icons.menu_book_rounded),
          const SizedBox(height: 10),
          ..._courses.map((c) => _CourseCard(course: c, onTap: onEducation)),
        ],
      );
}

// ── FIELD PRACTICE TAB ────────────────────────────────────────────────────────
class _FieldPracticeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StuSectionTitle('Assigned Farm', Icons.agriculture_rounded),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kisan Demonstration Farm - Plot 7B', style: AppTextStyles.headingSm),
                const SizedBox(height: 4),
                const Text('Ludhiana, Punjab · 2.5 Acres · Wheat & Paddy',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                const SizedBox(height: 12),
                _PracticeStep('1. Field Visit', 'Complete', true),
                _PracticeStep('2. Crop Observation', 'In Progress', false),
                _PracticeStep('3. Submit Report', 'Pending', false),
                _PracticeStep('4. Expert Review', 'Pending', false),
                _PracticeStep('5. Practice Record', 'Pending', false),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StuSectionTitle('My Field Visits', Icons.map_rounded),
          const SizedBox(height: 10),
          ..._fieldVisits.map((v) => _FieldVisitCard(visit: v)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.upload_file_rounded, color: Colors.white),
              label: const Text('Submit Observation Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeStep extends StatelessWidget {
  final String step, status;
  final bool done;
  const _PracticeStep(this.step, this.status, this.done);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: done ? AppColors.primaryGreen : AppColors.textGrey, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(step, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: done ? AppColors.textDark : AppColors.textGrey))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: done ? AppColors.lightGreen : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(status,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: done ? AppColors.primaryGreen : AppColors.textGrey)),
            ),
          ],
        ),
      );
}

// ── PROJECTS TAB ─────────────────────────────────────────────────────────────
class _ProjectsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StuSectionTitle('Research Projects', Icons.science_rounded),
          const SizedBox(height: 10),
          ..._projects.map((p) => _ProjectCard(p: p)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_rounded, color: AppColors.primaryGreen),
              label: const Text('New Research Project', style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.w700)),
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

class _ProjectCard extends StatelessWidget {
  final _Proj p;
  const _ProjectCard({required this.p});

  @override
  Widget build(BuildContext context) => Container(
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
                Expanded(child: Text(p.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(8)),
                  child: Text(p.status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryGreen)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(p.guide, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: p.progress,
              backgroundColor: const Color(0xFFE5EDE7),
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGreen),
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 4),
            Text('${(p.progress * 100).toInt()}% complete', style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
          ],
        ),
      );
}

// ── SHARED WIDGETS ────────────────────────────────────────────────────────────
class _StuSectionTitle extends StatelessWidget {
  final String text;
  final IconData icon;
  const _StuSectionTitle(this.text, this.icon);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: const Color(0xFF1D4ED8), size: 18),
          const SizedBox(width: 8),
          Text(text, style: AppTextStyles.headingSm),
        ],
      );
}

class _CourseCard extends StatelessWidget {
  final _Course course;
  final VoidCallback onTap;
  const _CourseCard({required this.course, required this.onTap});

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
                height: 48, width: 48,
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.menu_book_rounded, color: Color(0xFF1D4ED8), size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                    const SizedBox(height: 2),
                    Text('${course.instructor} · ${course.modules} modules', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: course.progress,
                      backgroundColor: const Color(0xFFE5EDE7),
                      valueColor: const AlwaysStoppedAnimation(Color(0xFF1D4ED8)),
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text('${(course.progress * 100).toInt()}%',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8))),
            ],
          ),
        ),
      );
}

class _FieldVisitCard extends StatelessWidget {
  final _Visit visit;
  const _FieldVisitCard({required this.visit});

  @override
  Widget build(BuildContext context) => Container(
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
              decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.nature_people_rounded, color: Color(0xFF047857), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(visit.farm, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text('${visit.date} · ${visit.crop}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: visit.completed ? AppColors.lightGreen : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                visit.completed ? 'Done' : 'Upcoming',
                style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w700,
                  color: visit.completed ? AppColors.primaryGreen : const Color(0xFFD97706),
                ),
              ),
            ),
          ],
        ),
      );
}

class _AssignmentCard extends StatelessWidget {
  final _Assignment a;
  const _AssignmentCard({required this.a});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Row(
          children: [
            const Icon(Icons.assignment_late_rounded, color: Color(0xFFD97706), size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(a.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark))),
            Text('Due: ${a.due}', style: const TextStyle(fontSize: 10, color: Color(0xFFD97706), fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

// ── DATA ──────────────────────────────────────────────────────────────────────
class _Course {
  final String name, instructor;
  final int modules;
  final double progress;
  const _Course(this.name, this.instructor, this.modules, this.progress);
}

class _Visit {
  final String farm, date, crop;
  final bool completed;
  const _Visit(this.farm, this.date, this.crop, this.completed);
}

class _Assignment {
  final String title, due;
  const _Assignment(this.title, this.due);
}

class _Proj {
  final String title, guide, status;
  final double progress;
  const _Proj(this.title, this.guide, this.status, this.progress);
}

const _courses = [
  _Course('Crop Science & Agronomy', 'Dr. Harpreet Singh', 12, 0.65),
  _Course('Soil Science & Nutrition', 'Dr. Maninder Kaur', 10, 0.40),
  _Course('Plant Pathology', 'Prof. Amarjit Pal', 8, 0.20),
  _Course('Agricultural Economics', 'Dr. Sunita Rao', 9, 0.75),
];

const _fieldVisits = [
  _Visit('Kisan Demo Farm - Plot 7B', 'Oct 5, 2026', 'Wheat & Paddy', true),
  _Visit('Research Station, Fatehgarh', 'Oct 15, 2026', 'Cotton', false),
  _Visit('Organic Farm, Gurdaspur', 'Oct 22, 2026', 'Maize', false),
];

const _assignments = [
  _Assignment('Crop Disease Lab Report - Session 3', 'Oct 8'),
  _Assignment('Soil pH Analysis Write-up', 'Oct 12'),
  _Assignment('Irrigation Efficiency Case Study', 'Oct 18'),
];

const _projects = [
  _Proj('Effect of Bio-fertilizers on Wheat Yield', 'Dr. H. Singh', 'Active', 0.60),
  _Proj('Drip Irrigation Water Savings in Punjab', 'Dr. M. Kaur', 'Active', 0.35),
  _Proj('Climate Impact on Paddy Cultivation', 'Prof. A. Pal', 'Planning', 0.10),
];
