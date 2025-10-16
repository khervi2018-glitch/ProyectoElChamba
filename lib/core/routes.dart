// 📂 lib/core/routes.dart
class Routes {
  // 🔹 Autenticación
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const authGate = '/auth_gate';
  static const roleRouter = '/role_router';

  // 🔹 Vistas principales por rol
  static const clientHome = '/client_home';
  static const workerHome = '/worker_home';

  // 🔹 Funcionalidades comunes
  static const map = '/map';
  static const search = '/search';
  static const chat = '/chat';

  // 🔹 Perfiles
  static const workerProfile = '/worker_profile';
  static const clientProfile = '/client_profile';

  // 🔹 Contratos
  static const contractDetail = '/contract_detail';
  static const contractsAdmin = '/contracts_admin';
  static const clientContracts = '/client_contracts';
  static const workerContractsHistory = '/worker_contracts_history';
  static const workerActiveContracts = '/worker_active_contracts';
  static const workList = '/work_list';

  // 🔹 Calificaciones
  static const rating = '/rating';
}
