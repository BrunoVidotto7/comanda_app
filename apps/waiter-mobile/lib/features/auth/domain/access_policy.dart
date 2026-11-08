import 'user_session.dart';

/// Ações que, no futuro, podem depender do perfil do usuário.
enum AppAction { closeCheck }

/// Ponto único de verificação de acesso. Libera tudo na V1, pois a matriz
/// de permissões ainda não foi definida (ver docs/BACKEND_INTEGRATION.md).
bool canPerform(UserSession session, AppAction action) => true;
