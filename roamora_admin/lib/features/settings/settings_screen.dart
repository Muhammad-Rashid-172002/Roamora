import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/admin_ui.dart';

class SettingsScreen extends StatelessWidget{const SettingsScreen({super.key});
 @override Widget build(BuildContext context)=>SingleChildScrollView(padding:const EdgeInsets.all(28),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  const PageHeader(title:'Admin settings',subtitle:'Platform controls and administrator workspace information.'),
  const SizedBox(height:22),
  Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(20),border:Border.all(color:AppColors.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('Administrator',style:TextStyle(fontWeight:FontWeight.w900,fontSize:17)),const SizedBox(height:16),
   ListTile(contentPadding:EdgeInsets.zero,leading:const CircleAvatar(backgroundColor:AppColors.softOrange,child:Icon(Icons.admin_panel_settings_outlined,color:AppColors.primary)),title:Text(FirebaseAuth.instance.currentUser?.email??'Admin'),subtitle:const Text('Firebase authenticated administrator')),
   const Divider(color:AppColors.border),
   SwitchListTile.adaptive(contentPadding:EdgeInsets.zero,value:true,onChanged:null,title:const Text('Real-time operations'),subtitle:const Text('Firestore live streams are enabled throughout the dashboard.')),
  ])),
  const SizedBox(height:16),
  Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(20),border:Border.all(color:AppColors.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('Production checklist',style:TextStyle(fontWeight:FontWeight.w900,fontSize:17)),const SizedBox(height:12),
   const _Check('Create admins/{uid} documents only from a trusted backend.'),
   const _Check('Deploy Firestore + Storage rules that block normal users from admin data.'),
   const _Check('Use Cloud Functions/backend for payments, payouts and destructive moderation.'),
   const _Check('Enable App Check, MFA for admins and audit logging before launch.'),
   const SizedBox(height:12),
   OutlinedButton.icon(onPressed:()async=>FirebaseFirestore.instance.collection('admin_audit_logs').add({'action':'admin_health_check','adminUid':FirebaseAuth.instance.currentUser?.uid,'createdAt':FieldValue.serverTimestamp()}),icon:const Icon(Icons.monitor_heart_outlined),label:const Text('Write audit health check')),
  ]))
 ]));
}
class _Check extends StatelessWidget{const _Check(this.text);final String text;@override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.check_circle_rounded,color:AppColors.success,size:19),const SizedBox(width:9),Expanded(child:Text(text,style:const TextStyle(color:AppColors.textSecondary,height:1.35)))]));}
