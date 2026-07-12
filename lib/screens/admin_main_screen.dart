import 'package:flutter/material.dart';
import '../models/chart_data_model.dart';
import 'onboarding_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/admin_user.dart';
import '../services/firestore_service.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({Key? key}) : super(key: key);

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;

  // Admin Data Models
  List<AdminUser> users = [
    AdminUser(
      id: '1',
      name: 'Sarah Mitchell',
      email: 'sarah.m@example.com',
      status: 'active',
      role: 'user',
      habits: 8,
      points: 450,
      joinedDate: '2024-01-15',
      lastActive: 'Active 2 hours ago',
      profileColor: const Color(0xFF60A5FA),
    ),
    AdminUser(
      id: '2',
      name: 'Alex Johnson',
      email: 'alex.j@example.com',
      status: 'active',
      role: 'user',
      habits: 5,
      points: 320,
      joinedDate: '2024-02-10',
      lastActive: 'Active 1 day ago',
      profileColor: const Color(0xFF60A5FA),
    ),
    AdminUser(
      id: '3',
      name: 'Admin User',
      email: 'admin@tinysteps.com',
      status: 'active',
      role: 'admin',
      habits: 12,
      points: 890,
      joinedDate: '2023-12-01',
      lastActive: 'Active Just now',
      profileColor: const Color(0xFF8B5CF6),
    ),
    AdminUser(
      id: '4',
      name: 'Jordan Lee',
      email: 'jordan.l@example.com',
      status: 'suspended',
      role: 'user',
      habits: 3,
      points: 150,
      joinedDate: '2024-03-05',
      lastActive: 'Active 1 week ago',
      profileColor: const Color(0xFF60A5FA),
    ),
    AdminUser(
      id: '5',
      name: 'Emily Taylor',
      email: 'emily.t@example.com',
      status: 'active',
      role: 'user',
      habits: 10,
      points: 620,
      joinedDate: '2024-01-20',
      lastActive: 'Active 3 hours ago',
      profileColor: const Color(0xFF60A5FA),
    ),
  ];

  List<HabitTemplate> habitTemplates = [
    HabitTemplate(
      id: '1',
      name: 'Drink water',
      category: 'Health',
      icon: Icons.local_drink,
      points: 5,
    ),
    HabitTemplate(
      id: '2',
      name: 'Morning meditation',
      category: 'Mindfulness',
      icon: Icons.self_improvement,
      points: 10,
    ),
    HabitTemplate(
      id: '3',
      name: 'Read 10 pages',
      category: 'Learning',
      icon: Icons.library_books,
      points: 15,
    ),
  ];

  List<String> motivationalMessages = [
    'Every small step counts! 🎯',
    'You are doing amazing! Keep going! 💪',
    'Progress over perfection! 🚀',
    'Your consistency is inspiring! ⭐',
    'Success is built on small habits! 🏆',
  ];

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
              gradient: const LinearGradient(colors: [Color(0xFF7B68EE), Color(0xFF4ECDC4)]),
            ),
            child: const Icon(Icons.shield, color: Colors.white),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tiny Steps', style: TextStyle(color: Color(0xFF2E7CF6), fontSize: 18, fontWeight: FontWeight.bold)),
            const Text('Welcome, user', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Icon(Icons.logout, color: const Color(0xFF6B7280)),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardScreen(),
          _buildUsersScreen(),
          _buildContentScreen(),
          _buildProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF2E7CF6),
        unselectedItemColor: const Color(0xFFD1D5DB),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.shield), label: 'Content'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // ============================================
  // DASHBOARD SCREEN
  // ============================================

  Widget _buildDashboardScreen() {
    int totalUsers = users.length;
    int activeUsers = users.where((u) => u.status == 'active').length;
    int totalHabits = users.fold<int>(0, (sum, user) => sum + user.habits);
    int completedToday = 3421;
    double successRate = 0.78;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Admin Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6))),
          const SizedBox(height: 8),
          const Text('Manage and monitor Tiny Steps', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          const SizedBox(height: 24),
          // Stats Grid
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStatCard(
                title: 'Total Users',
                value: totalUsers.toString(),
                subtitle: '+45 this week',
                icon: Icons.people,
                color: const Color(0xFF60A5FA),
                backgroundColor: const Color(0xFFEFF6FF),
              ),
              _buildStatCard(
                title: 'Active Today',
                value: activeUsers.toString(),
                subtitle: '69% engagement',
                icon: Icons.trending_up,
                color: const Color(0xFF10B981),
                backgroundColor: const Color(0xFFECFDF5),
              ),
              _buildStatCard(
                title: 'Total Habits',
                value: totalHabits.toString(),
                subtitle: 'Across all users',
                icon: Icons.radio_button_checked,
                color: const Color(0xFF8B5CF6),
                backgroundColor: const Color(0xFFFAF5FF),
              ),
              _buildStatCard(
                title: 'Completed Today',
                value: completedToday.toString(),
                subtitle: '${(successRate * 100).toStringAsFixed(0)}% success rate',
                icon: Icons.bar_chart,
                color: const Color(0xFFEA580C),
                backgroundColor: const Color(0xFFFEF3C7),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Daily Activity Chart
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.trending_up, color: Color(0xFF2E7CF6), size: 24),
                    SizedBox(width: 12),
                    Text('Daily Activity (Last 7 Days)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 250,
                  child: _buildAdminLineChart(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(fontSize: 11, color: color.withOpacity(0.7))),
        ],
      ),
    );
  }

  Widget _buildAdminLineChart() {
    List<ChartData> data = [
      ChartData('Mon', 50),
      ChartData('Tue', 75),
      ChartData('Wed', 65),
      ChartData('Thu', 100),
      ChartData('Fri', 85),
      ChartData('Sat', 60),
      ChartData('Sun', 70),
    ];

    return SizedBox(
      height: 280,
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
                    return Text(
                      data[index].day,
                      style: const TextStyle(fontSize: 12),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),

          // =====  الخطين (أزرق + أخضر) =====
          lineBarsData: [
            // الخط الأزرق Active Users
            LineChartBarData(
              isCurved: true,
              color: const Color(0xFF2E7CF6),
              barWidth: 3,
              dotData: FlDotData(show: true),
              spots: [
                for (int i = 0; i < data.length; i++)
                  FlSpot(i.toDouble(), data[i].completed.toDouble()),
              ],
            ),

            // الخط الأخضر Completed Tasks
            LineChartBarData(
              isCurved: true,
              color: const Color(0xFF10B981),
              barWidth: 3,
              dotData: FlDotData(show: true),
              spots: [
                for (int i = 0; i < data.length; i++)
                  FlSpot(i.toDouble(), (data[i].completed ~/ 2).toDouble()),
              ],
            ),
          ],
        ),
      ),
    );
  }


  // ============================================
  // USERS SCREEN
  // ============================================

  Widget _buildUsersScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('User Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E7CF6))),
          const SizedBox(height: 8),
          const Text('View, edit, and manage user accounts', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          const SizedBox(height: 24),
          // User Stats
          Row(
            children: [
              Expanded(
                child: _buildUserStatCard('5', 'Total Users', const Color(0xFF60A5FA)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildUserStatCard('4', 'Active', const Color(0xFF10B981)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildUserStatCard('1', 'Admins', const Color(0xFF8B5CF6)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Search and Filter
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name or email...',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF6B7280)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.filter_list, size: 18, color: Color(0xFF6B7280)),
                            SizedBox(width: 8),
                            Text('All Roles', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.filter_list, size: 18, color: Color(0xFF6B7280)),
                            SizedBox(width: 8),
                            Text('All Status', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Users List
          ...users.map((user) => _buildUserCard(user)).toList(),
        ],
      ),
    );
  }

  Widget _buildUserStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }

  Widget _buildUserCard(AdminUser user) {
    Color statusColor = user.status == 'active' ? const Color(0xFF10B981) : const Color(0xFFDC2626);
    String statusLabel = user.status == 'active' ? 'active' : 'suspended';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: user.profileColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  user.role == 'admin' ? Icons.shield : Icons.person,
                  color: user.profileColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937))),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.email, size: 14, color: Color(0xFF6B7280)),
                        const SizedBox(width: 6),
                        Expanded(child: Text(user.email, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)))),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const Icon(Icons.more_vert, color: Color(0xFF6B7280)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
              ),
              const SizedBox(width: 12),
              Text('${user.habits} habits', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              const SizedBox(width: 4),
              const Text('•', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              const SizedBox(width: 4),
              Text('${user.points} pts', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 12, color: Color(0xFF6B7280)),
              const SizedBox(width: 4),
              Text(user.joinedDate, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              const SizedBox(width: 12),
              const Text('•', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              const SizedBox(width: 12),
              Expanded(child: Text(user.lastActive, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)))),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================
  // CONTENT SCREEN
  // ============================================

  Widget _buildContentScreen() {
    return DefaultTabController(
      length: 2,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFDEF7FF), Color(0xFFFDF2F8)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Admin Panel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF8B5CF6))),
                        const SizedBox(height: 4),
                        const Text('Manage habit templates and motivational messages', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Tab Bar
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TabBar(
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelColor: const Color(0xFF2E7CF6),
                      unselectedLabelColor: const Color(0xFF6B7280),
                      tabs: const [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.copy),
                              SizedBox(width: 8),
                              Text('Templates'),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.message),
                              SizedBox(width: 8),
                              Text('Messages'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 600,
              child: TabBarView(
                children: [
                  _buildTemplatesTab(),
                  _buildMessagesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplatesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Habit Templates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF2E7CF6), Color(0xFF4ECDC4)]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 18),
                    SizedBox(width: 6),
                    Text('Add Template', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...habitTemplates.map((template) => _buildTemplateCard(template)).toList(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTemplateCard(HabitTemplate template) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(template.icon, color: const Color(0xFF2E7CF6), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(template.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937))),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(template.category, style: const TextStyle(fontSize: 12, color: Color(0xFF2E7CF6), fontWeight: FontWeight.w600)),
                    const SizedBox(width: 12),
                    Text('+${template.points} pts', style: const TextStyle(fontSize: 12, color: Color(0xFF10B981), fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              GestureDetector(
                onTap: () => _showEditTemplateDialog(template),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.edit, color: Color(0xFF2E7CF6), size: 16),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _showDeleteConfirmation(template.name),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.delete, color: Color(0xFFDC2626), size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditTemplateDialog(HabitTemplate template) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Habit Template'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: TextEditingController(text: template.name),
              decoration: const InputDecoration(
                hintText: 'Habit name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: TextEditingController(text: template.category),
              decoration: const InputDecoration(
                hintText: 'Category',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: TextEditingController(text: template.points.toString()),
              decoration: const InputDecoration(
                hintText: 'Points',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7CF6)),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Template'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            const Text('Motivational Messages', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2E7CF6), Color(0xFF4ECDC4)],
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          children: [
            Icon(Icons.add, color: Colors.white, size: 18),
            SizedBox(width: 6),
            Text(
              'Add Message',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      )

      ],
    ),
    const SizedBox(height: 16),
    ...motivationalMessages.asMap().entries.map((entry) {
    int index = entry.key;
    String message = entry.value;
    return _buildMessageCard(index, message);
    }).toList(),
    const SizedBox(height: 20),
    ],
    ),
    );
  }
  Widget _buildMessageCard(int index, String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2E7CF6).withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2E7CF6)),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937), fontWeight: FontWeight.w500),
            ),
          ),
          Column(
            children: [
              GestureDetector(
                onTap: () => _showEditMessageDialog(index, message),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.edit, color: Color(0xFF2E7CF6), size: 16),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _showDeleteMessageConfirmation(index),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.delete, color: Color(0xFFDC2626), size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  void _showEditMessageDialog(int index, String message) {
    TextEditingController controller = TextEditingController(text: message);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Message'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter motivational message',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                motivationalMessages[index] = controller.text;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7CF6)),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  void _showDeleteMessageConfirmation(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text('Are you sure you want to delete this message?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                motivationalMessages.removeAt(index);
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
// ============================================
// ADMIN PROFILE SCREEN
// ============================================
  Widget _buildProfileScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
          const SizedBox(height: 8),
          const Text('Manage your admin account information', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          const SizedBox(height: 24),
// Profile Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                    ),
                  ),
                  child: const Icon(Icons.shield, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text('user', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                const SizedBox(height: 4),
                const Text('admin@tinysteps.com', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2F8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF8B5CF6), width: 1.5),
                  ),
                  child: const Text('Admin Account', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF8B5CF6))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
// Admin Stats
          Row(
            children: [
              Expanded(
                child: _buildAdminStatCard('1247', 'Total Users', const Color(0xFF2E7CF6), Icons.people),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAdminStatCard('5834', 'Total Habits', const Color(0xFF8B5CF6), Icons.radio_button_checked),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildAdminStatCard('78%', 'Completion', const Color(0xFF10B981), Icons.trending_up),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAdminStatCard('14 days', 'Avg Streak', const Color(0xFFEA580C), Icons.local_fire_department),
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
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Account Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.edit, color: Color(0xFF2E7CF6), size: 16),
                          SizedBox(width: 6),
                          Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2E7CF6))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildAdminDetailRow('Name', 'user', Icons.person),
                const SizedBox(height: 16),
                _buildAdminDetailRow('Email', 'admin@tinysteps.com', Icons.email),
                const SizedBox(height: 16),
                _buildAdminDetailRow('Role', 'Administrator', Icons.shield),
                const SizedBox(height: 16),
                _buildAdminDetailRow('Member Since', 'December 1, 2023', Icons.calendar_today),
              ],
            ),
          ),
          const SizedBox(height: 20),
// System Health
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('System Health', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                const SizedBox(height: 20),
                _buildHealthRow('Server Status', 'Online', Colors.green),
                const SizedBox(height: 12),
                _buildHealthRow('Database', 'Healthy', Colors.green),
                const SizedBox(height: 12),
                _buildHealthRow('API Response', '120ms', Colors.green),
                const SizedBox(height: 12),
                _buildHealthRow('Users Online', '856 active', const Color(0xFF2E7CF6)),
              ],
            ),
          ),
          const SizedBox(height: 20),
// Admin Actions
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Admin Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                const SizedBox(height: 16),
                _buildActionButton('View System Logs', Icons.history, const Color(0xFF2E7CF6)),
                const SizedBox(height: 12),
                _buildActionButton('Export Database', Icons.download, const Color(0xFF10B981)),
                const SizedBox(height: 12),
                _buildActionButton('Backup Data', Icons.backup, const Color(0xFFFBBF24)),
                const SizedBox(height: 12),
                _buildActionButton('Clear Cache', Icons.delete_sweep, const Color(0xFFEC4899)),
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
                    const Icon(Icons.warning, color: Color(0xFFDC2626), size: 20),
                    const SizedBox(width: 12),
                    const Text('Danger Zone', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFDC2626))),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Deleting your admin account will remove all access to the admin panel. This action is permanent.',
                  style: TextStyle(fontSize: 13, color: Color(0xFFDC2626), height: 1.5),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFDC2626), width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.delete_forever, color: Color(0xFFDC2626), size: 18),
                      SizedBox(width: 8),
                      Text('Delete Admin Account', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFDC2626))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
// Logout Button
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade100,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const OnboardingScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: const Text('Logout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFDC2626))),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  Widget _buildAdminStatCard(String value, String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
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
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
  Widget _buildAdminDetailRow(String title, String value, IconData icon) {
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
            Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1F2937))),
          ],
        ),
      ],
    );
  }
  Widget _buildHealthRow(String label, String status, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
        ),
        Text(status, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }
  Widget _buildActionButton(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
          ),
          Icon(Icons.arrow_forward_ios, color: color, size: 16),
        ],
      ),
    );
  }
} // ✅ Close _AdminMainScreenState class
// ============================================
// ADMIN MODELS
// ============================================
class AdminUser {
  final String id;
  final String name;
  final String email;
  final String status;
  final String role;
  final int habits;
  final int points;
  final String joinedDate;
  final String lastActive;
  final Color profileColor;
  AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    required this.role,
    required this.habits,
    required this.points,
    required this.joinedDate,
    required this.lastActive,
    required this.profileColor,
  });
}
class HabitTemplate {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final int points;
  HabitTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.points,
  });
}