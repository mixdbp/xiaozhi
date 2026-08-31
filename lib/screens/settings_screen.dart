import 'package:flutter/material.dart';
import '../models/xiaozhi_settings.dart';

class SettingsScreen extends StatefulWidget {
  final XiaozhiSettings settings;
  final Future<void> Function(XiaozhiSettings) onSave;
  final Future<void> Function() onResetIdentity;
  const SettingsScreen({super.key,required this.settings,required this.onSave,required this.onResetIdentity});
  @override State<SettingsScreen> createState()=>_SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>{
  late final name=TextEditingController(text:widget.settings.assistantName);
  late final ota=TextEditingController(text:widget.settings.otaUrl);
  late final ws=TextEditingController(text:widget.settings.wsUrl);
  late final token=TextEditingController(text:widget.settings.token);
  late final device=TextEditingController(text:widget.settings.deviceId);
  late final client=TextEditingController(text:widget.settings.clientId);
  bool advanced=false,saving=false;
  Widget field(String label,TextEditingController c,{bool secret=false,bool enabled=true})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,obscureText:secret,enabled:enabled,decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(20,22,20,110),children:[
    const Text('Cài đặt',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900)),const SizedBox(height:5),const Text('Cấu hình kết nối và danh tính thiết bị',style:TextStyle(color:Colors.white54)),const SizedBox(height:22),
    Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[field('Tên trợ lý',name),field('OTA server',ota),SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Cài đặt nâng cao'),subtitle:const Text('Sửa trực tiếp WebSocket/token'),value:advanced,onChanged:(v)=>setState(()=>advanced=v)),if(advanced)...[field('WebSocket',ws),field('Token',token,secret:true)],field('Device ID',device,enabled:false),field('Client ID',client,enabled:false)]))),
    const SizedBox(height:14),Card(child:ListTile(contentPadding:const EdgeInsets.all(16),leading:Icon(widget.settings.provisioned?Icons.verified_rounded:Icons.link_off_rounded),title:Text(widget.settings.provisioned?'Đã liên kết':'Chưa liên kết'),subtitle:const Text('Device ID và Client ID được giữ cố định để tài khoản Xiaozhi nhận đúng thiết bị.'))),
    const SizedBox(height:18),FilledButton.icon(onPressed:saving?null:()async{setState(()=>saving=true);await widget.onSave(widget.settings.copyWith(assistantName:name.text.trim(),otaUrl:ota.text.trim(),wsUrl:advanced?ws.text.trim():widget.settings.wsUrl,token:advanced?token.text.trim():widget.settings.token));if(mounted){setState(()=>saving=false);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Đã lưu cấu hình')));}},icon:const Icon(Icons.save_rounded),label:const Text('Lưu'),style:FilledButton.styleFrom(minimumSize:const Size.fromHeight(54))),
    const SizedBox(height:10),OutlinedButton.icon(onPressed:widget.onResetIdentity,icon:const Icon(Icons.restart_alt_rounded),label:const Text('Tạo lại danh tính thiết bị'),style:OutlinedButton.styleFrom(minimumSize:const Size.fromHeight(50))),
  ]));
}
