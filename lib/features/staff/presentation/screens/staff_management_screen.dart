import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/staff/presentation/providers/staff_provider.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';

class StaffManagementScreen extends ConsumerStatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  ConsumerState<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends ConsumerState<StaffManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staffProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Team Performance & Access', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          _ActionButton(
            label: 'Add Team Member', 
            icon: Icons.person_add_rounded, 
            color: AppColors.primary,
            onTap: () => _showAddStaffDialog(context, ref),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPerformanceOverview(state.staff),
            const SizedBox(height: 32),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppColors.softShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildTableHeader(),
                    Expanded(
                      child: state.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : state.staff.isEmpty
                              ? _buildEmptyState()
                              : ListView.separated(
                                  itemCount: state.staff.length,
                                  separatorBuilder: (ctx, i) => Divider(height: 1, color: Colors.black.withOpacity(0.05)),
                                  itemBuilder: (ctx, i) => _StaffRow(
                                    member: state.staff[i],
                                    onEdit: () => _showAddStaffDialog(context, ref, member: state.staff[i]),
                                    onDelete: () => _confirmDelete(state.staff[i].id),
                                  ),
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceOverview(List<StaffMember> staff) {
    final totalSales = staff.fold(0.0, (sum, s) => sum + s.totalSales);
    final totalCommission = staff.fold(0.0, (sum, s) => sum + s.earnedCommission);

    return Row(
      children: [
        _KpiMiniCard(label: 'Total Team Sales', value: '₹${totalSales.toStringAsFixed(0)}', icon: Icons.trending_up_rounded, color: AppColors.primary),
        const SizedBox(width: 16),
        _KpiMiniCard(label: 'Commissions Due', value: '₹${totalCommission.toStringAsFixed(0)}', icon: Icons.account_balance_wallet_rounded, color: AppColors.warning),
        const SizedBox(width: 16),
        _KpiMiniCard(label: 'Active Members', value: staff.length.toString(), icon: Icons.group_rounded, color: AppColors.success),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: AppColors.background,
      child: Row(
        children: const [
          _TH('Team Member', flex: 3),
          _TH('Role', flex: 2),
          _TH('Commission %', flex: 2),
          _TH('Performance (Sales)', flex: 3),
          _TH('Commission Earned', flex: 3),
          _TH('Actions', flex: 2, align: TextAlign.end),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_add_rounded, size: 64, color: Colors.grey[200]),
          const SizedBox(height: 16),
          Text('No team members found', style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context, WidgetRef ref, {StaffMember? member}) {
    final nameCtrl = TextEditingController(text: member?.name);
    final emailCtrl = TextEditingController(text: member?.email);
    final passCtrl = TextEditingController(text: member?.password);
    final commCtrl = TextEditingController(text: member?.commissionRate.toString() ?? '0.0');
    StaffRole selectedRole = member?.role ?? StaffRole.staff;
    List<String> perms = List<String>.from(member?.permissions ?? []);

    final List<String> availablePerms = ['billing', 'inventory', 'reports', 'customers', 'expenses', 'settings'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(member == null ? 'Add Team Member' : 'Edit Member Details', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 540,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(label: 'FULL NAME', controller: nameCtrl, hint: 'e.g. John Doe'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: AppTextField(label: 'IDENTITY (EMAIL/ID)', controller: emailCtrl, hint: 'e.g. john@shop.com')),
                      const SizedBox(width: 16),
                      Expanded(child: AppTextField(label: 'COMMISSION %', controller: commCtrl, hint: 'e.g. 2.5', keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(label: 'ACCESS PASSWORD', controller: passCtrl, isPassword: true),
                  const SizedBox(height: 24),
                  
                  Align(alignment: Alignment.centerLeft, child: Text('ASSIGN ROLE', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1))),
                  const SizedBox(height: 12),
                  Row(
                    children: StaffRole.values.map((r) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ChoiceChip(
                        label: Text(r.name.toUpperCase()),
                        selected: selectedRole == r,
                        onSelected: (val) => setState(() => selectedRole = r),
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: selectedRole == r ? AppColors.primary : AppColors.textSecondary,
                          fontWeight: selectedRole == r ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),

                  if (selectedRole != StaffRole.owner) ...[
                    Align(alignment: Alignment.centerLeft, child: Text('PERMISSIONS', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1))),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: availablePerms.map((p) => FilterChip(
                        label: Text(p.toUpperCase(), style: const TextStyle(fontSize: 10)),
                        selected: perms.contains(p),
                        onSelected: (val) {
                          setState(() {
                            if (val) perms.add(p); else perms.remove(p);
                          });
                        },
                        selectedColor: AppColors.primary.withOpacity(0.1),
                        checkmarkColor: AppColors.primary,
                      )).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final m = StaffMember(
                  id: member?.id ?? '',
                  name: nameCtrl.text,
                  email: emailCtrl.text,
                  password: passCtrl.text,
                  role: selectedRole,
                  permissions: perms,
                  commissionRate: double.tryParse(commCtrl.text) ?? 0.0,
                  totalSales: member?.totalSales ?? 0.0,
                  earnedCommission: member?.earnedCommission ?? 0.0,
                );
                if (member == null) ref.read(staffProvider.notifier).addStaff(m);
                else ref.read(staffProvider.notifier).updateStaff(m);
                Navigator.pop(ctx);
              },
              child: Text(member == null ? 'Add Member' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove Member?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.error)),
        content: const Text('This will revoke all access for this team member immediately.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () { ref.read(staffProvider.notifier).deleteStaff(id); Navigator.pop(ctx); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Remove Permanently'),
          ),
        ],
      ),
    );
  }
}

class _StaffRow extends StatelessWidget {
  final StaffMember member;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _StaffRow({required this.member, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 3, 
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(member.name[0].toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(member.email, style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ],
            )
          ),
          Expanded(flex: 2, child: _RoleBadge(role: member.role)),
          Expanded(flex: 2, child: Text('${member.commissionRate}%', style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(flex: 3, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('₹${member.totalSales.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(value: (member.totalSales / 100000).clamp(0, 1), minHeight: 4, backgroundColor: AppColors.background, color: AppColors.success),
              ),
            ],
          )),
          Expanded(flex: 3, child: Text('₹${member.earnedCommission.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary))),
          Expanded(flex: 2, child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(icon: const Icon(Icons.edit_note_rounded, size: 22, color: Colors.blue), onPressed: onEdit),
              if (member.role != StaffRole.owner)
                IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 22), onPressed: onDelete),
            ],
          )),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final StaffRole role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    Color color = AppColors.primary;
    if (role == StaffRole.manager) color = AppColors.warning;
    if (role == StaffRole.staff) color = AppColors.textMuted;

    return UnconstrainedBox(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
        child: Text(role.name.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign align;
  const _TH(this.text, {required this.flex, this.align = TextAlign.start});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex, 
      child: Text(
        text.toUpperCase(), 
        style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1),
        textAlign: align,
      )
    );
  }
}

class _KpiMiniCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _KpiMiniCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20)),
                Text(label, style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        minimumSize: const Size(0, 44),
      ),
    );
  }
}
