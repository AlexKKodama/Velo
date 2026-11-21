import 'package:uuid/uuid.dart';

class SearchSessionManager {
    String? _currentToken;

    String get currentToken {
        return _currentToken ??= _generateToken();
    }

    void complete() {
        _currentToken = null;
    }

    void reset() {
        _currentToken = null;
    }

    String _generateToken() {
        return const Uuid().v4();
    }
}
