import '../models/branch_models.dart';

abstract final class BranchMockData {
  static const branches = <BranchDto>[
    BranchDto(
      id: 'br_kemang',
      name: 'Kemang Hub',
      code: 'KMG',
      address: 'Jl. Kemang Raya No. 12, Jakarta Selatan',
    ),
    BranchDto(
      id: 'br_bsd',
      name: 'BSD City',
      code: 'BSD',
      address: 'Jl. Raya Serpong, Tangerang Selatan',
    ),
    BranchDto(
      id: 'br_bekasi',
      name: 'Bekasi Timur',
      code: 'BKS',
      address: 'Jl. Ahmad Yani, Bekasi',
    ),
  ];

  static List<BranchDto> forUser(List<String> branchIds) {
    if (branchIds.isEmpty) return branches;
    return branches.where((b) => branchIds.contains(b.id)).toList();
  }
}
