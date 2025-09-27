import 'dart:async';
import 'package:ecommerce/features/products/products_bloc.dart';
import 'package:ecommerce/features/products/products_list.dart';
import 'package:ecommerce/features/account/account.dart';
import 'package:ecommerce/utils/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(MyApp(navigatorKey: navigatorKey));
}

class MyApp extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const MyApp({super.key, required this.navigatorKey});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ListProductBloc>(create: (_) => ListProductBloc()),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Sizer(
            builder: (context, orientation, deviceType) {
              SizeConfig().init(constraints, orientation);
              return MaterialApp(
                navigatorKey: widget.navigatorKey,
                debugShowCheckedModeBanner: false,
                title: 'Ecommerce',
                theme: ThemeData(
                  fontFamily: 'AdobeCleanUX',
                  scaffoldBackgroundColor: Colors.white,
                  primarySwatch: Colors.blue,
                ),
                home: const Splash(),
              );
            },
          );
        },
      ),
    );
  }
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  double _sliderValue = 0.0;
  bool showIcon = false;
  late AnimationController _controller;
  late Animation<double> _animation;
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    startSliderAnimation();
    _initializeAnimation();
  }

  void _initializeAnimation() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.forward();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => showIcon = true);
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _checkConnectivityAndNavigate();
      }
    });
  }

  void startSliderAnimation() {
    const duration = Duration(seconds: 3);
    const int steps = 28;
    const double endValue = 1.0;
    final increment = endValue / steps;
    final msPerStep = (duration.inMilliseconds / steps).floor();

    int step = 0;
    Timer.periodic(Duration(milliseconds: msPerStep), (timer) {
      if (!mounted) return timer.cancel();
      if (step < steps) {
        setState(() => _sliderValue += increment);
        step++;
      } else {
        setState(() => _sliderValue = endValue);
        timer.cancel();
      }
    });
  }

  Future<void> _checkConnectivityAndNavigate() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {
      // Offline: navigate to AccountScreen
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AccountScreen()),
        );
      }
    } else {
      // Online: fetch products and users
      context.read<ListProductBloc>().add(FetchProducts());
      context.read<ListProductBloc>().add(FetchUsers());
    }
  }

  void _navigateBasedOnProduct(List<dynamic> products) {
    final List<Map<String, dynamic>> typedUsers =
        users.cast<Map<String, dynamic>>();
    final List<Map<String, dynamic>> typedProducts =
        products.cast<Map<String, dynamic>>();

    List<Map<String, dynamic>> merged =
        typedProducts.map((post) {
          final user = typedUsers.firstWhere(
            (u) => u['id'] == post['userId'],
            orElse: () => {},
          );
          return {...post, 'user': user};
        }).toList();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ProductScreen(products: merged)),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ListProductBloc, ListProductState>(
      listener: (context, state) {
        if (state is ListProductLoaded) {
          Future.delayed(const Duration(milliseconds: 300), () {
            _navigateBasedOnProduct(state.products);
          });
        }
        if (state is ListUsersLoaded) {
          users =
              state.users
                  .map<Map<String, dynamic>>(
                    (e) => Map<String, dynamic>.from(e),
                  )
                  .toList();
        }
      },
      child: Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 200),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(width: 30),
                AnimatedOpacity(
                  opacity: showIcon ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 800),
                  child: ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: _animation.value,
                      child: Image.asset(
                        'assets/images/start_logo.png',
                        width: 300,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 200),
          ],
        ),
      ),
    );
  }
}
