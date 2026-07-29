import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';
import 'auth_gate.dart';
import 'theme.dart';
import 'bloc/dashboard_bloc.dart';
import 'bloc/shops_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QMAApp());
}

class QMAApp extends StatelessWidget {
  const QMAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DashboardBloc()..add(LoadDashboard())),
        BlocProvider(create: (_) => ShopsBloc()..add(LoadShops())),
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp(
        title: 'QMA',
        debugShowCheckedModeBanner: false,
        theme: QMATheme.light,
        darkTheme: QMATheme.dark,
        themeMode: ThemeMode.system,
        home: const AuthGate(),
      ),
    );
  }
}
