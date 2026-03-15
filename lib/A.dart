import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Navigation Demo',
      // initialRoute demonstrates initial route usage
      initialRoute: '/',
      // Basic named routes map
      routes: {
        '/': (context) => MainMenuPage(),
        '/named': (context) => NamedRoutesHomePage(),
        '/detail': (context) => DetailPage(),
        '/hero': (context) => HeroOriginPage(),
      },
      // Handle dynamic routes and deep links like /product/123
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '');
        // Example deep link: /product/123
        if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'product') {
          final id = uri.pathSegments.length > 1 ? uri.pathSegments[1] : null;
          return MaterialPageRoute(builder: (_) => ProductPage(productId: id));
        }

        // Fallback to named routes (the routes map above will handle common ones)
        return null; // let framework handle other named routes
      },
      // Example of a simple onUnknownRoute handler
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => UnknownPage(routeName: settings.name),
      ),
    );
  }
}

// ------------------- Main Menu -------------------
class MainMenuPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Navigation demo - Main Menu')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          DemoTile(
            title: '1. Imperative Navigator (push/pop)',
            subtitle:
                'Navigator.push, pop, pushReplacement, pushAndRemoveUntil',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ImperativeNavPage()),
            ),
          ),
          DemoTile(
            title: '2. Named Routes & Passing Data',
            subtitle: 'routes, arguments, ModalRoute',
            onTap: () => Navigator.pushNamed(context, '/named'),
          ),
          DemoTile(
            title: '3. Back Button Handling (PopScope example)',
            subtitle: 'Custom PopScope built using WillPopScope',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PopScopePage()),
            ),
          ),
          DemoTile(
            title: '4. Nested Navigation (Bottom Tabs with nested Navigators)',
            subtitle: 'Each tab keeps its own navigation stack',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NestedNavigationScaffold()),
            ),
          ),
          DemoTile(
            title: '5. Deep Linking - open /product/123',
            subtitle: 'Try Navigator.pushNamed(context, "/product/123")',
            onTap: () => Navigator.pushNamed(context, '/product/123'),
          ),
          DemoTile(
            title: '6. Router API (Navigator 2.0) - simple declarative demo',
            subtitle: 'Small RouterDelegate + RouteInformationParser demo',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => Router2DemoHost()),
            ),
          ),
          DemoTile(
            title: '7. Animations & Hero',
            subtitle: 'Hero widget and custom PageRouteBuilder transition',
            onTap: () => Navigator.pushNamed(context, '/hero'),
          ),
        ],
      ),
    );
  }
}

class DemoTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  DemoTile({required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

// ------------------- 1. Imperative Navigator -------------------
class ImperativeNavPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Imperative Navigator')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              child: Text('Push: Open Second Page'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SecondPage()),
              ),
            ),
            ElevatedButton(
              child: Text('PushReplacement: Login -> Dashboard example'),
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => ReplacementTargetPage()),
              ),
            ),
            ElevatedButton(
              child: Text('PushAndRemoveUntil: Clear stack and go to Home'),
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => ReplacementTargetPage()),
                (route) => false, // removes everything
              ),
            ),
            SizedBox(height: 12),
            Text('Also try popping from pages to return.'),
          ],
        ),
      ),
    );
  }
}

class SecondPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Second Page')),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('This page was pushed on top of the stack.'),
          SizedBox(height: 12),
          ElevatedButton(
            child: Text('Pop (back)'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text('Push a custom-transition page'),
            onPressed: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, anim, sec) => CustomTransitionPage(),
                transitionsBuilder: (context, anim, sec, child) {
                  final offsetAnim =
                      Tween(begin: Offset(1, 0), end: Offset.zero)
                          .animate(anim);
                  return SlideTransition(position: offsetAnim, child: child);
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class ReplacementTargetPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Replacement Target')),
      body: Center(child: Text('You replaced the previous route.')),
    );
  }
}

class CustomTransitionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Custom Transition')),
      body: Center(
          child: Text('This page used PageRouteBuilder slide transition.')),
    );
  }
}

// ------------------- 2. Named Routes & Passing Data -------------------
class NamedRoutesHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Named Routes Home')),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ElevatedButton(
            child: Text('Open Detail with simple String argument'),
            onPressed: () => Navigator.pushNamed(
              context,
              '/detail',
              arguments: 'Halo dari NamedRoutesHome!',
            ),
          ),
          ElevatedButton(
            child: Text('Open Detail with complex object'),
            onPressed: () => Navigator.pushNamed(
              context,
              '/detail',
              arguments: {'id': 42, 'message': 'Complex object example'},
            ),
          ),
        ]),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    return Scaffold(
      appBar: AppBar(title: Text('Detail Page')),
      body: Center(child: Text('Received arguments: ${args ?? 'no args'}')),
    );
  }
}

// ------------------- 3. PopScope (Back handling) -------------------
// Flutter still supports WillPopScope. To show the PopScope concept while
// keeping code compatible, we implement a small PopScope wrapper that uses
// WillPopScope internally. This avoids relying on SDK features that vary by
// channel while providing the API the user expects.

class PopScope extends StatelessWidget {
  final Widget child;
  final Future<bool> Function()? onWillPop;
  final bool canPop;

  PopScope({required this.child, this.onWillPop, this.canPop = true});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop ?? () async => canPop,
      child: child,
    );
  }
}

class PopScopePage extends StatefulWidget {
  @override
  _PopScopePageState createState() => _PopScopePageState();
}

class _PopScopePageState extends State<PopScopePage> {
  bool _isDirty = true; // pretend there's an unsaved form

  Future<bool> _onWillPop() async {
    if (!_isDirty) return true;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Unsaved changes'),
        content: Text('You have unsaved changes. Leave anyway?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('No')),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Yes')),
        ],
      ),
    );
    return shouldLeave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(title: Text('PopScope Example')),
        body: Padding(
          padding: EdgeInsets.all(16),
          child: Column(children: [
            Text('Toggle the "unsaved" state and try the back button.'),
            SwitchListTile(
              title: Text('Has unsaved changes'),
              value: _isDirty,
              onChanged: (v) => setState(() => _isDirty = v),
            ),
            ElevatedButton(
              child: Text('Programmatically pop'),
              onPressed: () => Navigator.pop(context),
            ),
          ]),
        ),
      ),
    );
  }
}

// ------------------- 4. Nested Navigation -------------------
class NestedNavigationScaffold extends StatefulWidget {
  @override
  _NestedNavigationScaffoldState createState() =>
      _NestedNavigationScaffoldState();
}

class _NestedNavigationScaffoldState extends State<NestedNavigationScaffold> {
  int _currentIndex = 0;

  // Each tab has its own Navigator
  final List<GlobalKey<NavigatorState>> _navKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  Future<bool> _onWillPop() async {
    final isFirstRouteInCurrentTab =
        !await _navKeys[_currentIndex].currentState!.maybePop();
    if (isFirstRouteInCurrentTab) {
      // If not on the first tab, go to first tab instead of popping app
      if (_currentIndex != 0) {
        setState(() => _currentIndex = 0);
        return false;
      }
    }
    // Let system handle back button if on first route of first tab
    return isFirstRouteInCurrentTab;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(title: Text('Nested Navigation - Bottom Tabs')),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _buildTabNavigator(0, 'Home Tab', Colors.blue),
            _buildTabNavigator(1, 'Profile Tab', Colors.green),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabNavigator(int index, String title, Color color) {
    return Navigator(
      key: _navKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
            builder: (context) => TabRootPage(title: title, color: color));
      },
    );
  }
}

class TabRootPage extends StatelessWidget {
  final String title;
  final Color color;
  TabRootPage({required this.title, required this.color});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: color.withOpacity(0.05),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: TextStyle(fontSize: 22)),
          SizedBox(height: 12),
          ElevatedButton(
            child: Text('Push inside this tab'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => TabInnerPage(title: '$title - Inner')),
            ),
          ),
        ]),
      ),
    );
  }
}

class TabInnerPage extends StatelessWidget {
  final String title;
  TabInnerPage({required this.title});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('Inner page inside tab stack')),
    );
  }
}

// ------------------- 5. Deep Linking example handled in onGenerateRoute -------------------
class ProductPage extends StatelessWidget {
  final String? productId;
  ProductPage({this.productId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Product $productId')),
      body: Center(child: Text('Deep linked product id: $productId')),
    );
  }
}

class UnknownPage extends StatelessWidget {
  final String? routeName;
  UnknownPage({this.routeName});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Unknown route')),
      body: Center(child: Text('Unknown route: ${routeName ?? "null"}')),
    );
  }
}

// ------------------- 6. Navigator 2.0 - Minimal declarative example -------------------

class Router2DemoHost extends StatefulWidget {
  @override
  _Router2DemoHostState createState() => _Router2DemoHostState();
}

class _Router2DemoHostState extends State<Router2DemoHost> {
  final delegate = SimpleRouterDelegate();
  final parser = SimpleRouteInformationParser();

  @override
  Widget build(BuildContext context) {
    return Router(
      routerDelegate: delegate,
      routeInformationParser: parser,
    );
  }
}

// Simple representation of app state
class SimpleRoutePath {
  final String? id;
  final bool isHome;
  SimpleRoutePath.home()
      : id = null,
        isHome = true;
  SimpleRoutePath.details(this.id) : isHome = false;
}

class SimpleRouteInformationParser
    extends RouteInformationParser<SimpleRoutePath> {
  @override
  Future<SimpleRoutePath> parseRouteInformation(RouteInformation info) async {
    final uri = Uri.parse(info.location ?? '');
    if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'details') {
      final id = uri.pathSegments.length > 1 ? uri.pathSegments[1] : null;
      return SimpleRoutePath.details(id);
    }
    return SimpleRoutePath.home();
  }

  @override
  RouteInformation restoreRouteInformation(SimpleRoutePath configuration) {
    if (configuration.isHome) return RouteInformation(location: '/');
    return RouteInformation(location: '/details/${configuration.id}');
  }
}

class SimpleRouterDelegate extends RouterDelegate<SimpleRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<SimpleRoutePath> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  String? _selectedId;

  @override
  SimpleRoutePath get currentConfiguration {
    if (_selectedId == null) return SimpleRoutePath.home();
    return SimpleRoutePath.details(_selectedId);
  }

  void _handleTapped(String id) {
    _selectedId = id;
    notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: [
        MaterialPage(
            child: Scaffold(
          appBar: AppBar(title: Text('Router 2.0 Demo - Home')),
          body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ElevatedButton(
                  onPressed: () => _handleTapped('a'),
                  child: Text('Open details a')),
              ElevatedButton(
                  onPressed: () => _handleTapped('b'),
                  child: Text('Open details b')),
            ]),
          ),
        )),
        if (_selectedId != null)
          MaterialPage(
              child: RouterDetailsPage(
                  id: _selectedId!,
                  onBack: () {
                    _selectedId = null;
                    notifyListeners();
                  })),
      ],
      onPopPage: (route, result) {
        if (!route.didPop(result)) return false;
        if (_selectedId != null) {
          _selectedId = null;
          notifyListeners();
        }
        return true;
      },
    );
  }

  @override
  Future<void> setNewRoutePath(SimpleRoutePath configuration) async {
    if (configuration.isHome) {
      _selectedId = null;
    } else {
      _selectedId = configuration.id;
    }
  }
}

class RouterDetailsPage extends StatelessWidget {
  final String id;
  final VoidCallback onBack;
  RouterDetailsPage({required this.id, required this.onBack});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Details $id')),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Details for $id'),
          SizedBox(height: 12),
          ElevatedButton(onPressed: onBack, child: Text('Back')),
        ]),
      ),
    );
  }
}

// ------------------- 7. Hero animation example -------------------
class HeroOriginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hero origin')),
      body: Center(
        child: GestureDetector(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => HeroDestinationPage())),
          child: Hero(
            tag: 'logo',
            child: FlutterLogo(size: 80),
          ),
        ),
      ),
    );
  }
}

class HeroDestinationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hero destination')),
      body: Center(
        child: Hero(tag: 'logo', child: FlutterLogo(size: 250)),
      ),
    );
  }
}

// if you want to explore GoRouter or AutoRoute, add their packages
// in pubspec.yaml and follow their docs. This single-file demo avoids third
// party packages so it is easy to run as-is.
