import 'package:flutter/material.dart';
import '../../data/models/family_member.dart';
import '../../core/constants/colors.dart';

class MemberCard extends StatelessWidget {
  final FamilyMember member;
  final VoidCallback onTap;
  final VoidCallback onAddRelative;
  final bool isHighlighted;

  const MemberCard({
    super.key,
    required this.member,
    required this.onTap,
    required this.onAddRelative,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    bool isMale = member.gender == 'Male';
    Color genderColor = isMale ? Colors.blue : Colors.pink;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 180, // Increased width to fit names better
        height: 80,
        decoration: BoxDecoration(
          color: isHighlighted ? Colors.amber.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isHighlighted 
              ? Border.all(color: Colors.amber, width: 3)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
            BoxShadow(
              color: genderColor,
              offset: const Offset(-4, 0),
              blurRadius: 0,
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Hero(
                      tag: 'avatar_${member.id}',
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: genderColor.withOpacity(0.1),
                        backgroundImage: member.profilePicture != null && member.profilePicture != 'test' 
                            ? NetworkImage(member.profilePicture!) 
                            : null,
                        child: member.profilePicture == null || member.profilePicture == 'test'
                            ? Icon(
                                isMale ? Icons.male : Icons.female,
                                color: genderColor,
                                size: 24,
                              )
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1, // Changed to 1 line to prevent awkward breaks
                          overflow: TextOverflow.ellipsis, // Ellipsis if still too long
                        ),
                        const SizedBox(height: 2),
                        Text(
                          member.relation,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: IconButton(
                      icon: Icon(Icons.add_circle, size: 24, color: AppColors.primary.withOpacity(0.8)),
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      onPressed: onAddRelative,
                      tooltip: "Add Relative",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
