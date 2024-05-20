import '../../../../helpers/app_common.dart';
import 'custom_tab_page.dart';
import 'custom_view_pager.dart';

class CustomBody extends StatelessWidget {
  const CustomBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomViewPager(
      tabs: _getTabs(),
      pages: _getPages(),
    );
  }

  List<Widget> _getTabs() => const [
        CustomTabPage(title: 'A', icon: Icons.add),
        CustomTabPage(title: 'B', icon: Icons.add),
        CustomTabPage(title: 'C', icon: Icons.add),
        CustomTabPage(title: 'D', icon: Icons.add),
        CustomTabPage(title: 'E', icon: Icons.add),
      ];

  List<Widget> _getPages() => const [
        Center(child: Text('A')),
        Center(child: Text('B')),
        Center(child: Text('C')),
        Center(child: Text('D')),
        Center(child: Text('E')),
      ];
}
