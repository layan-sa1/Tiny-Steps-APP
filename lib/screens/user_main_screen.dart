// ============================================
// USER MAIN SCREEN WITH BOTTOM NAVIGATION
// ============================================
import 'package:flutter/material.dart';
import '../main.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/habit_model.dart';
import '../models/chart_data_model.dart';
import '../models/badge_model.dart' as models;
import 'onboarding_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/habits_service.dart';

class UserMainScreen extends StatefulWidget {
  const UserMainScreen({Key? key}) : super(key: key);

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  int _selectedIndex = 0;
  int totalPoints = 0;
  int dayStreak = 0;
  int completedHabits = 0;
  int activeHabits = 0;


  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Color(0xFF2E7CF6), Color(0xFF4ECDC4)]),
            ),
            child: const Icon(Icons.person, color: Colors.white),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tiny Steps', style: TextStyle(color: Color(0xFF2E7CF6),
                fontSize: 18,
                fontWeight: FontWeight.bold)),
            const Text('Welcome, user',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(
                    Icons.emoji_events, color: Color(0xFF2E7CF6), size: 18),
                const SizedBox(width: 6),
                Text('$totalPoints pts', style: const TextStyle(
                    color: Color(0xFF2E7CF6),
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHabitsScreen(),
          _buildProgressScreen(),
          _buildRewardsScreen(),
          _buildSettingsScreen(),
          _buildIdeasScreen(),
          _buildProfileScreen(context),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF2E7CF6),
        unselectedItemColor: const Color(0xFFD1D5DB),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Habits'),
          BottomNavigationBarItem(
              icon: Icon(Icons.trending_up), label: 'Progress'),
          BottomNavigationBarItem(
              icon: Icon(Icons.card_giftcard), label: 'Rewards'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Settings'),
          BottomNavigationBarItem(icon: Icon(Icons.lightbulb), label: 'Ideas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // ============================================
  // HABITS SCREEN
  // ============================================

  Widget _buildHabitsScreen() {
    return StreamBuilder<List<Habit>>(
      stream: HabitsService.instance.userHabitsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error loading habits: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final habits = snapshot.data ?? [];
        final completedToday =
            habits.where((h) => h.completedToday).length;

        // نحدّث أرقام الإحصائيات (بسيط كبداية)
        activeHabits = habits.length;
        completedHabits = completedToday;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Today's Progress Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Today's Progress",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        Text(
                          "$completedToday/${habits.length}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2E7CF6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: habits.isEmpty
                            ? 0
                            : completedToday / habits.length,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF2E7CF6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Habits',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showAddHabitDialog(),
                    child: const Text(
                      '+ Add',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2E7CF6),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (habits.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'You don’t have any habits yet.\nTap “+ Add” to create your first habit.',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                    ),
                  ),
                )
              else
                ...habits.map(_buildHabitCard).toList(),
            ],
          ),
        );
      },
    );
  }


  Widget _buildHabitCard(Habit habit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
        border: Border.all(
            color: habit.completedToday ? habit.color.withOpacity(0.3) : Colors
                .grey.shade200, width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: habit.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(habit.icon, color: habit.color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(habit.name, style: const TextStyle(fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937))),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(habit.category, style: const TextStyle(
                        fontSize: 12, color: Color(0xFF2E7CF6))),
                    const SizedBox(width: 12),
                    Icon(Icons.local_fire_department, size: 14,
                        color: Colors.red),
                    const SizedBox(width: 4),
                    Text('${habit.streak} day', style: const TextStyle(
                        fontSize: 12, color: Color(0xFF6B7280))),
                    const SizedBox(width: 12),
                    Text('+${habit.points} pts', style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () async {
              // القيمة الجديدة
              final newValue = !habit.completedToday;

              // تحديث سريع في الواجهة (اختياري عشان تحسين الإحساس)
              setState(() {
                habit.completedToday = newValue;
              });

              // تحديث في Firestore (اللي من خلاله يتحدث progress فوق)
              await HabitsService.instance
                  .toggleHabitCompletedToday(habit.id, newValue);
            },
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: habit.completedToday ? habit.color : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                habit.completedToday ? Icons.check : Icons.radio_button_unchecked,
                color: habit.completedToday ? Colors.white : Colors.grey.shade400,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddHabitDialog() {
    final nameController = TextEditingController();
    final categoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final category = categoryController.text.trim();

                if (name.isEmpty) return;

                await HabitsService.instance.addHabit(
                  title: name,
                  category: category.isEmpty ? 'General' : category,
                  points: 5,
                );

                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }


  // ============================================
  // PROGRESS SCREEN
  // ============================================

  Widget _buildProgressScreen() {
    List<ChartData> chartData = [
      ChartData('Mon', 2),
      ChartData('Tue', 3),
      ChartData('Wed', 5),
      ChartData('Thu', 4),
      ChartData('Fri', 6),
      ChartData('Sat', 3),
      ChartData('Sun', 4),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Progress', style: TextStyle(fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7CF6))),
          const SizedBox(height: 8),
          const Text('Track your habit journey over time',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildFilterButton('Daily', true),
                    _buildFilterButton('Weekly', false),
                    _buildFilterButton('Monthly', false),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.radio_button_checked,
                                  color: Color(0xFF2E7CF6), size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('6', style: TextStyle(fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7CF6))),
                                Text('Completed', style: TextStyle(
                                    fontSize: 12, color: Color(0xFF6B7280))),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                  Icons.bookmark, color: Color(0xFF34D399),
                                  size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('75%', style: TextStyle(fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF34D399))),
                                Text('Success Rate', style: TextStyle(
                                    fontSize: 12, color: Color(0xFF6B7280))),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEDD5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.local_fire_department,
                                  color: Color(0xFFEA580C), size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('12', style: TextStyle(fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFEA580C))),
                                Text('Day Streak', style: TextStyle(
                                    fontSize: 12, color: Color(0xFF6B7280))),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text("Today's Progress", style: TextStyle(fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937))),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Progress', style: TextStyle(
                        fontSize: 14, color: Color(0xFF6B7280))),
                    const Text('6 / 8 habits', style: TextStyle(fontSize: 14,
                        color: Color(0xFF2E7CF6),
                        fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: 0.75,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF2E7CF6)),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 200,
                  child: _buildLineChart(chartData),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
        border: Border.all(
            color: isSelected ? const Color(0xFF2E7CF6) : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isSelected ? const Color(0xFF2E7CF6) : const Color(0xFF6B7280),
        ),
      ),
    );
  }

  Widget _buildLineChart(List<ChartData> data) {
    return SizedBox(
      height: 250,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index < data.length) {
                    return Text(data[index].day,
                        style: const TextStyle(fontSize: 12));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: [
                for (int i = 0; i < data.length; i++)
                  FlSpot(i.toDouble(), data[i].completed.toDouble())
              ],
              barWidth: 3,
              color: const Color(0xFF2E7CF6),
              dotData: FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }


// ... (continue to part 3 for Rewards, Settings, Ideas, Profile)

// ============================================
// REWARDS SCREEN
// ============================================

  Widget _buildRewardsScreen() {
    List<models.Badge> badges = [
      models.Badge(
        id: '1',
        title: 'First Step',
        description: 'Complete your first habit',
        icon: Icons.sentiment_satisfied_alt,
        color: const Color(0xFFFBBF24),
        earned: true,
      ),
      models.Badge(
        id: '2',
        title: 'Week Warrior',
        description: 'Maintain a 7-day streak',
        icon: Icons.flash_on,
        color: const Color(0xFFEC4899),
        earned: true,
      ),
      models.Badge(
        id: '3',
        title: 'Perfectionist',
        description: 'Complete all habits in one day',
        icon: Icons.auto_awesome,
        color: const Color(0xFF60A5FA),
        earned: true,
      ),
      models.Badge(
        id: '4',
        title: 'Century Club',
        description: 'Complete 100 total habits',
        icon: Icons.emoji_events,
        color: const Color(0xFFEA580C),
        earned: true,
      ),
      models.Badge(
        id: '5',
        title: 'Consistency King',
        description: '30 day streak',
        icon: Icons.shield_outlined,
        color: const Color(0xFF6B7280),
        earned: false,
      ),
      models.Badge(
        id: '6',
        title: 'Early Bird',
        description: '5 times before 8 AM',
        icon: Icons.lock_outline,
        color: const Color(0xFF9CA3AF),
        earned: false,
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Level Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFDEF7FF), Color(0xFFE0F2FE)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Level 2', style: TextStyle(fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2E7CF6))),
                    const SizedBox(height: 4),
                    const Text('Learner', style: TextStyle(fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937))),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('245 points', style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2E7CF6))),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: 200,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: 245 / 495,
                                  minHeight: 8,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: const AlwaysStoppedAnimation<
                                      Color>(Color(0xFF2E7CF6)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                                '250 points to Level 3', style: TextStyle(
                                fontSize: 12, color: Color(0xFF6B7280))),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.1), blurRadius: 10)
                    ],
                  ),
                  child: const Icon(
                      Icons.star, color: Color(0xFF2E7CF6), size: 50),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Earned Badges', style: TextStyle(fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937))),
              Text('${badges
                  .where((b) => (b as models.Badge).earned)
                  .length}/6'
                  , style: const TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E7CF6))),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badges.length,
            itemBuilder: (context, index) {
              final badge = badges[index];
              return _buildBadgeCard(badge);
            },
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('How to Earn Points', style: TextStyle(fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937))),
                const SizedBox(height: 16),
                _buildPointsRow('Complete a habit', '+5-15 pts'),
                const SizedBox(height: 12),
                _buildPointsRow('Maintain a streak', '+10 pts/day'),
                const SizedBox(height: 12),
                _buildPointsRow('Earn a badge', '+50 pts'),
                const SizedBox(height: 12),
                _buildPointsRow('Perfect day (100%)', '+25 pts'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeCard(models.Badge badge) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: badge.earned ? Colors.white : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: badge.earned ? badge.color.withOpacity(0.3) : Colors.grey
              .shade300,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: badge.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(badge.icon, color: badge.color, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937)),
              ),
              const SizedBox(height: 4),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
              ),
            ],
          ),
          if (!badge.earned)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock, color: Colors.white, size: 14),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPointsRow(String label, String points) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
        Text(points, style: const TextStyle(fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF10B981))),
      ],
    );
  }

// ============================================
// IDEAS SCREEN
// ============================================

  Widget _buildIdeasScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Suggestions & Feedback', style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF10B981))),
                const SizedBox(height: 8),
                const Text('Help us improve Tiny Steps with your ideas',
                    style: TextStyle(fontSize: 14, color: Color(0xFF374151))),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showSubmitIdeaDialog(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: const Color(0xFF10B981), width: 2),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.send, color: Color(0xFF10B981),
                                  size: 18),
                              SizedBox(width: 8),
                              Text('Submit Idea', style: TextStyle(fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF10B981))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF6B7280),
                              width: 1),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.collections_bookmark,
                                color: Color(0xFF6B7280), size: 18),
                            SizedBox(width: 8),
                            Text('Browse Ideas', style: TextStyle(fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Popular Suggestions', style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937))),
          const SizedBox(height: 16),
          _buildIdeaCard(
            title: 'Dark Mode Support',
            description: 'Add a dark theme option for better night usage',
            votes: 234,
            category: 'Feature',
            categoryColor: const Color(0xFF60A5FA),
          ),
          const SizedBox(height: 12),
          _buildIdeaCard(
            title: 'Social Challenges',
            description: 'Compete with friends on habit streaks',
            votes: 189,
            category: 'Feature',
            categoryColor: const Color(0xFF60A5FA),
          ),
          const SizedBox(height: 12),
          _buildIdeaCard(
            title: 'Calendar View',
            description: 'See completed habits on a calendar',
            votes: 156,
            category: 'Feature',
            categoryColor: const Color(0xFF60A5FA),
          ),
          const SizedBox(height: 12),
          _buildIdeaCard(
            title: 'Export Statistics',
            description: 'Export habit data as PDF or CSV',
            votes: 98,
            category: 'Feature',
            categoryColor: const Color(0xFF60A5FA),
          ),
        ],
      ),
    );
  }

  Widget _buildIdeaCard({
    required String title,
    required String description,
    required int votes,
    required String category,
    required Color categoryColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937))),
                    const SizedBox(height: 4),
                    Text(description, style: const TextStyle(
                        fontSize: 13, color: Color(0xFF6B7280))),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  category,
                  style: TextStyle(fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: categoryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                  Icons.thumb_up_outlined, size: 16, color: Color(0xFF6B7280)),
              const SizedBox(width: 6),
              Text('$votes votes', style: const TextStyle(
                  fontSize: 12, color: Color(0xFF6B7280))),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: const Text('Vote', style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E7CF6))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSubmitIdeaDialog(BuildContext context) {
    String selectedCategory = 'Feature';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          StatefulBuilder(
            builder: (context, setState) =>
                Padding(
                  padding: EdgeInsets.only(bottom: MediaQuery
                      .of(context)
                      .viewInsets
                      .bottom),
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Suggestions & Feedback', style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981))),
                          const SizedBox(height: 8),
                          const Text(
                              'Help us improve Tiny Steps with your ideas',
                              style: TextStyle(
                                  fontSize: 14, color: Color(0xFF6B7280))),
                          const SizedBox(height: 24),
                          const Text('Category', style: TextStyle(fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151))),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildCategoryChip(
                                    'Feature', selectedCategory ==
                                    'Feature', () =>
                                    setState(() =>
                                    selectedCategory = 'Feature')),
                                const SizedBox(width: 8),
                                _buildCategoryChip('Bug', selectedCategory ==
                                    'Bug', () =>
                                    setState(() => selectedCategory = 'Bug')),
                                const SizedBox(width: 8),
                                _buildCategoryChip(
                                    'Improvement', selectedCategory ==
                                    'Improvement', () =>
                                    setState(() =>
                                    selectedCategory = 'Improvement')),
                                const SizedBox(width: 8),
                                _buildCategoryChip('Other', selectedCategory ==
                                    'Other', () =>
                                    setState(() => selectedCategory = 'Other')),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text('Title', style: TextStyle(fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151))),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: const TextField(
                              decoration: InputDecoration(
                                hintText: 'Brief summary of your idea...',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.all(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Description', style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151))),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: const TextField(
                              maxLines: 4,
                              decoration: InputDecoration(
                                hintText: 'Describe your idea in detail.\nWhat problem does it solve?\nHow would it work?',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.all(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(
                                  0xFF10B981), Color(0xFF2E7CF6)]),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.send, color: Colors.white,
                                      size: 18),
                                  SizedBox(width: 8),
                                  Text('Submit Suggestion', style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF2E7CF6) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF2E7CF6) : const Color(
                0xFF6B7280),
          ),
        ),
      ),
    );
  }

// ============================================
// SETTINGS SCREEN
// ============================================

  Widget _buildSettingsScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Settings', style: TextStyle(fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937))),
          const SizedBox(height: 8),
          const Text('Manage your app preferences and notifications',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          const SizedBox(height: 24),
          // General Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                          Icons.public, color: Color(0xFF2E7CF6), size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('General', style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937))),
                        Text('App preferences and display',
                            style: TextStyle(fontSize: 12, color: Color(
                                0xFF6B7280))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSettingRow(
                    'Language', 'English', Icons.arrow_forward_ios),
                const SizedBox(height: 16),
                _buildSettingRow('Theme', 'Light', Icons.arrow_forward_ios),
                const SizedBox(height: 16),
                _buildSettingRow(
                    'Time Format', '12 Hour', Icons.arrow_forward_ios),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Notifications Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                          Icons.notifications, color: Color(0xFF2E7CF6),
                          size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notifications', style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937))),
                        Text('Manage how you receive updates',
                            style: TextStyle(fontSize: 12, color: Color(
                                0xFF6B7280))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildNotificationToggle(
                    'Push Notifications', 'Receive alerts on your device',
                    true),
                const SizedBox(height: 16),
                _buildNotificationToggle(
                    'Email Notifications', 'Get updates via email', false),
                const SizedBox(height: 16),
                _buildNotificationToggle(
                    'Daily Reminders', 'Get reminded to check in', true),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Reminder Time', style: TextStyle(fontSize: 14,
                          color: Color(0xFF374151),
                          fontWeight: FontWeight.w600)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Text('9:00 AM', style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2E7CF6))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildNotificationToggle(
                    'Sound Effects', 'Play sounds on interactions', false),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Volume', style: TextStyle(fontSize: 12,
                              color: Color(0xFF6B7280))),
                          const Text('70%', style: TextStyle(fontSize: 12,
                              color: Color(0xFF6B7280))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: 0.7,
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade300,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(
                              0xFF2E7CF6)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Privacy & Data Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                          Icons.privacy_tip, color: Color(0xFFDC2626),
                          size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Privacy & Data', style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937))),
                        Text('Control your data and privacy',
                            style: TextStyle(fontSize: 12, color: Color(
                                0xFF6B7280))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildNotificationToggle(
                    'Anonymous Analytics', 'Help us improve the app', false),
                const SizedBox(height: 16),
                _buildNotificationToggle(
                    'Data Sharing', 'Share progress with community', false),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                          Icons.download, color: Color(0xFF6B7280), size: 20),
                      const SizedBox(width: 12),
                      const Text('Export My Data', style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151))),
                      const Spacer(),
                      Text('Download all your data in JSON format',
                          style: TextStyle(
                              fontSize: 12, color: Color(0xFF6B7280))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: const Color(0xFFDC2626), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.delete_forever, color: Color(0xFFDC2626),
                          size: 20),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text('Delete Account', style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFDC2626))),
                      ),
                      Text('Permanently delete your account', style: TextStyle(
                          fontSize: 12, color: Color(0xFFDC2626))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                  colors: [Color(0xFF2E7CF6), Color(0xFF4ECDC4)]),
            ),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.save, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text('Save Settings', style: TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSettingRow(String title, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151))),
        Row(
          children: [
            Text(value,
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
            const SizedBox(width: 8),
            Icon(icon, color: Colors.grey.shade400, size: 16),
          ],
        ),
      ],
    );
  }

  Widget _buildNotificationToggle(String title, String subtitle, bool value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151))),
            const SizedBox(height: 4),
            Text(subtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
          ],
        ),
        Switch(
          value: value,
          onChanged: (newValue) {
            setState(() {
              // Update your state variable here if needed
            });
          },          activeColor: const Color(0xFF2E7CF6),
        ),
      ],
    );
  }



// ============================================
// PROFILE SCREEN
// ============================================

  Widget _buildProfileScreen(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profile', style: TextStyle(fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937))),
          const SizedBox(height: 8),
          const Text('Manage your account information',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          const SizedBox(height: 24),
          // Profile Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E7CF6), Color(0xFF4ECDC4)],
                    ),
                  ),
                  child: const Icon(
                      Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text('user', style: TextStyle(fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937))),
                const SizedBox(height: 4),
                const Text('user@tinysteps.com',
                    style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: const Color(0xFF2E7CF6), width: 1.5),
                  ),
                  child: const Text('User Account', style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E7CF6))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                    '245', 'Total Points', const Color(0xFF2E7CF6),
                    Icons.emoji_events),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                    '8', 'Active Habits', const Color(0xFF10B981),
                    Icons.radio_button_checked),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                    '12', 'Day Streak', const Color(0xFFEA580C),
                    Icons.local_fire_department),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                    '156', 'Completed', const Color(0xFF60A5FA),
                    Icons.check_circle),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Account Details
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Account Details', style: TextStyle(fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937))),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.edit, color: Color(0xFF2E7CF6), size: 16),
                          SizedBox(width: 6),
                          Text('Edit', style: TextStyle(fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2E7CF6))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildDetailRow('Name', 'user', Icons.person),
                const SizedBox(height: 16),
                _buildDetailRow('Email', 'user@tinysteps.com', Icons.email),
                const SizedBox(height: 16),
                _buildDetailRow(
                    'Member Since', 'January 15, 2024', Icons.calendar_today),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Danger Zone
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDC2626), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                        Icons.warning, color: Color(0xFFDC2626), size: 20),
                    const SizedBox(width: 12),
                    const Text('Danger Zone', style: TextStyle(fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626))),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Deleting your account is permanent and cannot be undone. All your data will be lost.',
                  style: TextStyle(
                      fontSize: 13, color: Color(0xFFDC2626), height: 1.5),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: const Color(0xFFDC2626), width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.delete_forever, color: Color(0xFFDC2626),
                          size: 18),
                      SizedBox(width: 8),
                      Text('Delete Account', style: TextStyle(fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFDC2626))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Logout Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const OnboardingScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade100,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Logout', style: TextStyle(fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDC2626))),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }


  Widget _buildStatCard(String value, String label, Color color,
      IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF2E7CF6), size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937))),
          ],
        ),
      ],
    );
  }
}