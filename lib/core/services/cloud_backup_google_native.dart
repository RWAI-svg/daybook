import 'cloud_backup_drive.dart';
import 'cloud_backup_models.dart';
import 'cloud_backup_oauth.dart';

/// 经系统账号服务授权 Google Drive 的接口（测试可替换为假实现）。
abstract interface class GoogleDriveNativeAuth {
  /// 本机可以尝试系统授权：Android 且配置了 Web 客户端 ID。
  bool get isSupported;

  /// 弹出账号选择与授权。用户取消返回 null；本机无法使用系统授权时抛出
  /// [CloudNativeAuthUnavailable]。
  Future<CloudOAuthToken?> authorize(List<String> scopes);

  /// 静默换取新的访问令牌；账号已退出或撤销授权时抛出
  /// [CloudBackupFailure.sessionExpired]。
  Future<CloudOAuthToken> refresh(CloudOAuthToken current, List<String> scopes);
}

/// Daybook 不做系统账号授权：google_sign_in 的网页实现一启动就从 Google
/// 加载脚本，所以不带这个依赖。
class PlayServicesGoogleDriveAuth implements GoogleDriveNativeAuth {
  @override
  bool get isSupported => false;

  @override
  Future<CloudOAuthToken?> authorize(List<String> scopes) async =>
      throw CloudNativeAuthUnavailable('not available');

  @override
  Future<CloudOAuthToken> refresh(
    CloudOAuthToken current,
    List<String> scopes,
  ) async =>
      throw const CloudBackupException(CloudBackupFailure.sessionExpired);
}
