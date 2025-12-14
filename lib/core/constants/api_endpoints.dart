class ApiEndpoints {
  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyOtp = '/auth/verify-otp';
  static const String verify2FA = '/auth/verify-2fa';
  static const String registerHmacSecret = '/auth/register-hmac-secret';

  // Analytics endpoints
  static const String dashboardAnalytics = '/analytics/dashboard';
  
  // FD endpoints
  static const String fdBase = '/fd';
  static const String fdWithFiles = '/fd/with-files';
  static const String fdSummary = '/fd/summary';
  
  // RD endpoints
  static const String rdBase = '/rd';
  static const String rdWithFiles = '/rd/with-files';
  static const String rdSummary = '/rd/summary';
  
  // NSC endpoints
  static const String nscBase = '/nsc';
  static const String nscWithFiles = '/nsc/with-files';
  static const String nscSummary = '/nsc/summary';
  static const String nscCalculate = '/nsc/calculate';
  
  // Stock endpoints
  static const String stockBase = '/stocks';
  static const String stockSummary = '/stocks/summary';
  static const String stockPortfolio = '/stocks/portfolio';
  static const String stockSearch = '/stocks/search';
  static const String stockValidate = '/stocks/validate';
  static const String stockUpdatePrices = '/stocks/update-prices';
  static const String stockWatchlist = '/stocks/watchlist';
  
  // Mutual Fund endpoints
  static const String mutualFundBase = '/mutual-funds';
  static const String mutualFundSummary = '/mutual-funds/summary';
  static const String mutualFundAnalytics = '/mutual-funds/analytics';
  static const String mutualFundPortfolio = '/mutual-funds/portfolio';
  static const String mutualFundInsights = '/mutual-funds/insights';
  static const String mutualFundTransactions = '/mutual-funds/transactions';
  static const String mutualFundUpdateNav = '/mutual-funds/update-nav';
  
  // PPF endpoints
  static const String ppfBase = '/ppf';
  
  // Cryptocurrency endpoints
  static const String cryptoBase = '/cryptocurrency';
  static const String cryptoSummary = '/cryptocurrency/summary';
  static const String cryptoPortfolio = '/cryptocurrency/portfolio';
  static const String cryptoUpdatePrices = '/cryptocurrency/update-prices';
  
  // Jewelry Valuation endpoints
  static const String jewelryBase = '/jewelry';
  static const String jewelryPrices = '/jewelry/prices';
  static const String jewelryCalculate = '/jewelry/calculate';
  
  // Donation endpoints
  static const String donationBase = '/donations';
  static const String donationSummary = '/donations/summary';
  static const String donationSalarySettings = '/donations/salary-settings';
  static const String donationSalarySettingsHistory = '/donations/salary-settings/history';
  static const String donationMonthlyContributions = '/donations/monthly-contributions';
  static const String donationGenerateContributions = '/donations/generate-contributions';
  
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
    String? bankName,
    int? tenureMonths,
    int? maturityMonth,
  }) {
    final queryParams = <String, dynamic>{};
    if (status != null) queryParams['status'] = status;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
    if (bankName != null) queryParams['bankName'] = bankName;
    if (tenureMonths != null) queryParams['tenureMonths'] = tenureMonths;
    if (maturityMonth != null) queryParams['maturityMonth'] = maturityMonth;
    
    if (queryParams.isEmpty) return rdBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$rdBase?$query';
  }
  
  // Helper methods for NSC endpoints
  static String nscById(String id) => '/nsc/$id';
  static String nscByIdWithFiles(String id) => '/nsc/$id/with-files';
  static String nscList({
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
    
    if (queryParams.isEmpty) return nscBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$nscBase?$query';
  }
  static String nscDocuments(String id) => '/nsc/$id/documents';
  static String nscDeleteDocument(String id, String documentId) => '/nsc/$id/documents/$documentId';
  
  // Helper methods for Stock endpoints
  static String stockById(String id) => '/stocks/$id';
  static String stockList({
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
    
    if (queryParams.isEmpty) return stockBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$stockBase?$query';
  }
  static String stockUpdatePricesById(String id) => '/stocks/$id/update-prices';
  static String stockDocuments(String id) => '/stocks/$id/documents';
  static String stockPriceHistory(String id) => '/stocks/$id/price-history';
  
  // Helper methods for Mutual Fund endpoints
  static String mutualFundById(String id) => '/mutual-funds/$id';
  static String mutualFundList({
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
    
    if (queryParams.isEmpty) return mutualFundBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$mutualFundBase?$query';
  }
  static String mutualFundUpdateNavById(String id) => '/mutual-funds/$id/update-nav';
  static String mutualFundNavFromIsin(String isin) => '/mutual-funds/nav-from-isin?isin=$isin';
  static String mutualFundDocuments(String id) => '/mutual-funds/$id/documents';
  static String updateSipEntry(String sipEntryId) => '/mutual-funds/sip-entries/$sipEntryId';
  static String deleteSipEntry(String sipEntryId) => '/mutual-funds/sip-entries/$sipEntryId';
  
  // Helper methods for PPF endpoints
  static String ppfById(String id) => '/ppf/$id';
  static String ppfMaturity(String id) => '/ppf/$id/maturity';
  static String ppfContributions(String id) => '/ppf/$id/contributions';
  static String ppfFYStatus(String id) => '/ppf/$id/fy-status';
  static String ppfDeleteContribution(String id, String contributionId) => '/ppf/$id/contributions/$contributionId';
  static String ppfList({
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) {
    final queryParams = <String, dynamic>{};
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
    
    if (queryParams.isEmpty) return ppfBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$ppfBase?$query';
  }
  
  // Helper methods for Cryptocurrency endpoints
  static String cryptoById(String id) => '/cryptocurrency/$id';
  static String cryptoList({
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
    
    if (queryParams.isEmpty) return cryptoBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$cryptoBase?$query';
  }
  static String cryptoUpdatePricesById(String id) => '/cryptocurrency/$id/update-prices';
  static String cryptoDocuments(String id) => '/cryptocurrency/$id/documents';
  
  // Helper methods for file endpoints
  static String fileDownload(String documentId) => '/files/download/$documentId';
  static String filePresignedUrl(String documentId) => '/files/presigned-url/$documentId';
  static String deleteDocument(String fdId, String documentId) => '/fd/$fdId/documents/$documentId';
  
  // Helper methods for RD installments
  static String rdInstallments(String rdId) => '/rd/$rdId/installments';
  static String rdInstallmentById(String rdId, String installmentId) => '/rd/$rdId/installments/$installmentId';
  static String rdPayInstallment(String rdId, String installmentId) => '/rd/$rdId/installments/$installmentId/pay';
  static String rdDeleteDocument(String rdId, String documentId) => '/rd/$rdId/documents/$documentId';
  
  // Helper methods for Jewelry endpoints
  static String jewelryGoldPrice({String unit = 'gram', String currency = 'INR'}) => 
      '/jewelry/prices/gold?unit=$unit&currency=$currency';
  static String jewelrySilverPrice({String unit = 'gram', String currency = 'INR'}) => 
      '/jewelry/prices/silver?unit=$unit&currency=$currency';
  static String jewelryAllPrices({String unit = 'gram', String currency = 'INR'}) => 
      '/jewelry/prices?unit=$unit&currency=$currency';
  static String jewelryPurityOptions(String metalType) => '/jewelry/purity-options/$metalType';
  
  // Jewelry Items endpoints
  static const String jewelryItems = '/jewelry/items';
  static String jewelryItemById(String id) => '/jewelry/items/$id';
  static String jewelryItemValuation(String id) => '/jewelry/items/$id/update-valuation';
  static String jewelryItemDocuments(String id) => '/jewelry/items/$id/documents';
  static const String jewelryItemsSummary = '/jewelry/items/summary';
  
  // Bank Account endpoints
  static const String bankAccountsBase = '/bank-accounts';
  static const String bankAccountsSummary = '/bank-accounts/summary';
  static String bankAccountById(String id) => '/bank-accounts/$id';
  static String bankAccountsList({
    String? bankName,
    String? accountType,
    bool? isActive,
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) {
    final queryParams = <String, dynamic>{};
    if (bankName != null) queryParams['bankName'] = bankName;
    if (accountType != null) queryParams['accountType'] = accountType;
    if (isActive != null) queryParams['isActive'] = isActive;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
    
    if (queryParams.isEmpty) return bankAccountsBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$bankAccountsBase?$query';
  }
  
  // Credit Card endpoints
  static const String creditCardsBase = '/credit-cards';
  static const String creditCardsSummary = '/credit-cards/summary';
  static String creditCardById(String id) => '/credit-cards/$id';
  static String creditCardsList({
    String? bankName,
    String? cardType,
    String? cardNetwork,
    bool? isActive,
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) {
    final queryParams = <String, dynamic>{};
    if (bankName != null) queryParams['bankName'] = bankName;
    if (cardType != null) queryParams['cardType'] = cardType;
    if (cardNetwork != null) queryParams['cardNetwork'] = cardNetwork;
    if (isActive != null) queryParams['isActive'] = isActive;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
    
    if (queryParams.isEmpty) return creditCardsBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$creditCardsBase?$query';
  }
  
  // Helper methods for Donation endpoints
  static String donationById(String id) => '/donations/$id';
  static String donationDocuments(String id) => '/donations/$id/documents';
  static String donationList({
    int? limit,
    int? offset,
    String? startDate,
    String? endDate,
    String? donationType,
  }) {
    final queryParams = <String, dynamic>{};
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;
    if (startDate != null) queryParams['startDate'] = startDate;
    if (endDate != null) queryParams['endDate'] = endDate;
    if (donationType != null) queryParams['donationType'] = donationType;
    
    if (queryParams.isEmpty) return donationBase;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$donationBase?$query';
  }
  static String monthlyContributionsList({
    String? startDate,
    String? endDate,
    bool? includeContributed,
  }) {
    final queryParams = <String, dynamic>{};
    if (startDate != null) queryParams['startDate'] = startDate;
    if (endDate != null) queryParams['endDate'] = endDate;
    if (includeContributed != null) queryParams['includeContributed'] = includeContributed;
    
    if (queryParams.isEmpty) return donationMonthlyContributions;
    
    final query = queryParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$donationMonthlyContributions?$query';
  }
}
