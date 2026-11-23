import 'package:flutter/material.dart';

class ButtonGem extends StatelessWidget {
  const ButtonGem({
    super.key,
    required this.isSelected,
    required this.onTap,
  });

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? const Color(0xFF332B28) : Colors.transparent,
            width: 2,
          ),
        ),
        child: CircleAvatar(
          radius: 24,
          backgroundColor: isSelected
              ? const Color(0xFF332B28)
              : const Color(0xFFF3F3F3),
        ),
      ),
    );
  }
}
