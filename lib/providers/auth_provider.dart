/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Provider d'authentification - Gestion de l'état de l'authentification
/// ==========================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

/// États possibles de l'authentification
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Provider pour gérer l'état de l'authentification
class AuthProvider with ChangeNotifier {
  final UserRepository _userRepository;
  final FlutterSecureStorage _secureStorage;

  AuthStatus _status = AuthStatus.initial;
  User? _currentUser;
  String? _errorMessage;

  AuthProvider({
    UserRepository? userRepository,
    FlutterSecureStorage? secureStorage,
  })  : _userRepository = userRepository ?? UserRepository(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  // Getters
  AuthStatus get status => _status;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  /// Vérifier si l'utilisateur est déjà connecté (au démarrage de l'app)
  Future<void> checkAuthStatus() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final isLoggedIn = await _secureStorage.read(key: StorageKeys.isLoggedIn);
      
      if (isLoggedIn == 'true') {
        final userId = await _secureStorage.read(key: StorageKeys.userId);
        if (userId != null) {
          _currentUser = await _userRepository.getUserById(userId);
          if (_currentUser != null) {
            _status = AuthStatus.authenticated;
          } else {
            await _clearSession();
            _status = AuthStatus.unauthenticated;
          }
        } else {
          _status = AuthStatus.unauthenticated;
        }
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = ErrorMessages.authError;
    }

    notifyListeners();
  }

  /// Connexion de l'utilisateur
  Future<bool> login(String username, String password, {bool rememberMe = false}) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Authentifier l'utilisateur
      final user = await _userRepository.authenticate(username, password);

      if (user != null) {
        _currentUser = user;
        
        // Sauvegarder la session
        await _secureStorage.write(key: StorageKeys.userId, value: user.id);
        await _secureStorage.write(key: StorageKeys.username, value: user.username);
        await _secureStorage.write(key: StorageKeys.isLoggedIn, value: 'true');
        await _secureStorage.write(key: StorageKeys.rememberMe, value: rememberMe.toString());

        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        _status = AuthStatus.error;
        _errorMessage = ErrorMessages.invalidCredentials;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = ErrorMessages.authError;
      notifyListeners();
      return false;
    }
  }

  /// Déconnexion de l'utilisateur
  Future<void> logout() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      await _clearSession();
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
    } catch (e) {
      _errorMessage = ErrorMessages.unknownError;
    }

    notifyListeners();
  }

  /// Effacer la session stockée
  Future<void> _clearSession() async {
    await _secureStorage.delete(key: StorageKeys.userId);
    await _secureStorage.delete(key: StorageKeys.username);
    await _secureStorage.delete(key: StorageKeys.isLoggedIn);
    await _secureStorage.delete(key: StorageKeys.userToken);
  }

  /// Effacer le message d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
