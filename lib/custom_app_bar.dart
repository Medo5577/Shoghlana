import 'package:flutter/material.dart';

class ShoghlanaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titleText;

  const ShoghlanaAppBar({super.key, required this.titleText});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 10,
      shadowColor: Colors.black.withAlpha(51),
      toolbarHeight: 80,
      automaticallyImplyLeading: false, // No default back button
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
          gradient: LinearGradient(
            colors: [Color(0xff1BC5AC), Color(0xff3EB4E4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      leadingWidth: 80,
      leading: Padding(
        padding: const EdgeInsets.only(right: 20.0),
        child: CircleAvatar(
          backgroundColor: const Color(0xffFBC02D),
          child: Icon(
            Icons.person_search_rounded,
            color: Colors.blue.shade800,
            size: 30,
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(left: 20.0),
          child: Center(
            child: Text(
              titleText,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 26,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(80.0);
}
