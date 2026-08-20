import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../dashboard/dashboard_screen.dart';
import '../verifications/verifications_screen.dart';
import '../users/users_screen.dart';
import '../experiences/experiences_screen.dart';
import '../bookings/bookings_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override State<AdminShell> createState() => _AdminShellState();
}
class _AdminShellState extends State<AdminShell> {
  int index = 0;
  static const items = [
    ('Overview', Icons.space_dashboard_outlined),
    ('Verifications', Icons.verified_user_outlined),
    ('Users', Icons.people_alt_outlined),
    ('Experiences', Icons.explore_outlined),
    ('Bookings', Icons.confirmation_number_outlined),
    ('Reports & Safety', Icons.gpp_maybe_outlined),
    ('Settings', Icons.settings_outlined),
  ];
  final pages = const [DashboardScreen(), VerificationsScreen(), UsersScreen(), ExperiencesScreen(), BookingsScreen(), ReportsScreen(), SettingsScreen()];

  @override Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 980;
    if (!desktop) {
      return Scaffold(
        appBar: AppBar(title: const Text('Roamora Admin', style: TextStyle(fontWeight: FontWeight.w900)), actions: [IconButton(onPressed: ()=>FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout_rounded))]),
        drawer: Drawer(child: SafeArea(child: _nav(closeAfter: true))),
        body: pages[index],
      );
    }
    return Scaffold(body: Row(children: [
      SizedBox(width: 250, child: _nav()),
      Expanded(child: Column(children: [
        Container(height: 72, padding: const EdgeInsets.symmetric(horizontal: 28), decoration: const BoxDecoration(color: AppColors.surface, border: Border(bottom: BorderSide(color: AppColors.border))), child: Row(children: [
          Expanded(child: Text(items[index].$1, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17))),
          const Icon(Icons.shield_rounded, color: AppColors.success, size: 18), const SizedBox(width: 7),
          Text(FirebaseAuth.instance.currentUser?.email ?? 'Administrator', style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
          const SizedBox(width: 12),
          IconButton(tooltip: 'Sign out', onPressed: ()=>FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout_rounded)),
        ])),
        Expanded(child: pages[index]),
      ])),
    ]));
  }

  Widget _nav({bool closeAfter=false}) => Container(
    color: AppColors.sidebar,
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
    child: Column(children: [
      const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Row(children: [
        Icon(Icons.travel_explore_rounded, color: AppColors.primary, size: 31), SizedBox(width: 10),
        Text('ROAMORA', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
      ])),
      const SizedBox(height: 30),
      Expanded(child: ListView.separated(itemCount: items.length, separatorBuilder: (_,__)=>const SizedBox(height:6), itemBuilder: (_,i){
        final selected = i==index;
        return Material(color: selected ? const Color(0xFF2A2826) : Colors.transparent, borderRadius: BorderRadius.circular(13), child: ListTile(
          dense: true, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          leading: Icon(items[i].$2, color: selected ? Colors.white : const Color(0xFFA9A39E)),
          title: Text(items[i].$1, style: TextStyle(color: selected ? Colors.white : const Color(0xFFC2BDB8), fontWeight: selected ? FontWeight.w800 : FontWeight.w600, fontSize: 13)),
          onTap: () { setState(()=>index=i); if(closeAfter) Navigator.pop(context); },
        ));
      })),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF242220), borderRadius: BorderRadius.circular(14)), child: const Row(children:[
        Icon(Icons.lock_outline_rounded,color:Color(0xFFAAA49F),size:18), SizedBox(width:9),
        Expanded(child:Text('Protected admin workspace',style:TextStyle(color:Color(0xFFAAA49F),fontSize:11.5)))
      ]))
    ]),
  );
}
