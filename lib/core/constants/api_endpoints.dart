class ApiEndpoints {
  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyOtp = '/auth/verify-otp';
  static const String verify2FA = '/auth/verify-2fa';
  static const String registerHmacSecret = '/auth/register-hmac-secret';
  
  // FD endpoints
  static const String fdBase = '/fd';
  static const String fdWithFiles = '/fd/with-files';
  static const String fdSummary = '/fd/summary';
  
  // RD endpoints
  static const String rdBase = '/rd';
  static const String rdWithFiles = '/rd/with-files';
  static const String rdSummary = '/rd/summary';
  
  // File/Document endpoints
  static const String filesBase = '/files';
  
  // Helper methods for FD endpoints
  static String fdById(String id) => '/fd/$id';
  static String fdByIdWithFiles(String id) => '/fd/$id/with-files';
  static String fdList({
    String? status,
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) {
    final queryParams = <String, dynamic>{};
    if (status != null) queryParams['status'] = status;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
    
    if (queryParams.isEmpty) return fdBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$fdBase?$query';
  }
  
  // Helper methods for RD endpoints
  static String rdById(String id) => '/rd/$id';
  static String rdByIdWithFiles(String id) => '/rd/$id/with-files';
  static String rdList({
    String? status,
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) {
    final queryParams = <String, dynamic>{};
    if (status != null) queryParams['status'] = status;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
    
    if (queryParams.isEmpty) return rdBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$rdBase?$query';
  }
  
  // Helper methods for file endpoints
  static String fileDownload(String documentId) => '/files/download/$documentId';
  static String filePresignedUrl(String documentId) => '/files/presigned-url/$documentId';
  static String deleteDocument(String fdId, String documentId) => '/fd/$fdId/documents/$documentId';
  
  // Helper methods for RD installments
  static String rdInstallments(String rdId) => '/rd/$rdId/installments';
  static String rdInstallmentById(String rdId, String installmentId) => '/rd/$rdId/installments/$installmentId';
  static String rdPayInstallment(String rdId, String installmentId) => '/rd/$rdId/installments/$installmentId/pay';
  static String rdDeleteDocument(String rdId, String documentId) => '/rd/$rdId/documents/$documentId';
}
