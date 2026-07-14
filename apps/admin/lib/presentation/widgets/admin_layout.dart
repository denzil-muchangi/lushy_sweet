import 'package:flutter/material.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:admin_app/presentation/widgets/sidebar_widget.dart';
import 'package:admin_app/presentation/widgets/top_bar.dart';

class AdminLayout extends StatefulWidget {
  final Widget child;
  final SidebarXController controller;

  const AdminLayout({
    super.key,
    required this.child,
    required this.controller,
  });

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  final _key = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;

    return Scaffold(
      key: _key,
      drawer: SidebarWidget(controller: widget.controller),
      body: Row(
        children: [
          if (isDesktop) SidebarWidget(controller: widget.controller),
          Expanded(
            child: Column(
              children: [
                TopBar(
                  onMenuPressed: isDesktop ? null : () => _key.currentState?.openDrawer(),
                ),
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
