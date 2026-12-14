import 'package:flutter/material.dart';

class Session4LanguagePicker extends StatelessWidget {
  const Session4LanguagePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.dark = false,
    this.dropdownKey,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool dark;
  final Key? dropdownKey;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : const Color(0xFF07144F);
    const labels = ['English', 'Tagalog', 'Bisaya'];
    const codes = ['en', 'tl', 'ceb'];
    return Container(
      width: 150,
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF17345C) : const Color(0xDDF0FBFF),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF00C9EF), width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x55007FBE), blurRadius: 7, offset: Offset(0, 3)),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: dropdownKey,
          value: value,
          isDense: true,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: ink, size: 18),
          dropdownColor:
              dark ? const Color(0xFF17345C) : const Color(0xFFE8F9FF),
          style:
              TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w600),
          items: [
            for (var i = 0; i < codes.length; i++)
              DropdownMenuItem(value: codes[i], child: Text(labels[i])),
          ],
          selectedItemBuilder: (context) => [
            for (final label in labels)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Image.asset(
                  'assets/images/Glossy globe with E, T, and B.png',
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ]),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}
