import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/provisioning_service.dart';

class ActivationDialog extends StatelessWidget {
  final ActivationInfo info;
  final VoidCallback onCancel;
  const ActivationDialog({super.key, required this.info, required this.onCancel});

  @override Widget build(BuildContext context) {
    return PopScope(canPop: false, child: Dialog(
      backgroundColor: const Color(0xFF141827),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 56,height:56,decoration: BoxDecoration(color: const Color(0xFF765FFF).withOpacity(.16), shape: BoxShape.circle), child: const Icon(Icons.link_rounded, color: Color(0xFFBEB4FF))),
        const SizedBox(height:18),
        const Text('Liên kết với Xiaozhi', style: TextStyle(fontSize:22,fontWeight:FontWeight.w800)),
        const SizedBox(height:8),
        const Text('Mở xiaozhi.me và nhập mã liên kết bên dưới.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60,height:1.45)),
        const SizedBox(height:20),
        Container(width: double.infinity,padding: const EdgeInsets.symmetric(vertical:18),decoration: BoxDecoration(color: Colors.white.withOpacity(.055),borderRadius: BorderRadius.circular(20),border: Border.all(color: Colors.white.withOpacity(.08))),
          child: Text(info.code, textAlign: TextAlign.center, style: const TextStyle(fontSize:34,fontWeight:FontWeight.w900,letterSpacing:8))),
        if (info.message.trim().isNotEmpty) ...[const SizedBox(height:12), Text(info.message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54,fontSize:12))],
        const SizedBox(height:22),
        FilledButton.icon(onPressed: () => launchUrl(Uri.parse('https://xiaozhi.me'), mode: LaunchMode.externalApplication), icon: const Icon(Icons.open_in_new_rounded), label: const Text('Mở xiaozhi.me'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50))),
        const SizedBox(height:8),
        TextButton(onPressed: onCancel, child: const Text('Hủy liên kết')),
        const SizedBox(height:4),
        const Row(mainAxisAlignment: MainAxisAlignment.center, children:[SizedBox(width:14,height:14,child:CircularProgressIndicator(strokeWidth:2)),SizedBox(width:8),Text('Đang chờ xác nhận…',style:TextStyle(color:Colors.white54,fontSize:12))])
      ])),
    ));
  }
}
