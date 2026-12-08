import 'package:flutter/material.dart';

class IdentityNoticeBanner extends StatelessWidget {
  const IdentityNoticeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBE6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD591), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info_outline_rounded, color: Color(0xFFFA8C16), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'After identity is verified, you can not edit your name and date of birth',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF8C4B00),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
