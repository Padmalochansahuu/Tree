import 'package:flutter/material.dart';
import '../../data/models/family_member.dart';
import '../../utils/tree_layout_helper.dart';
import 'member_card.dart';

class TreeView extends StatelessWidget {
  final FamilyMember root;
  final Map<String, RenderNode> layout;
  final Function(FamilyMember) onMemberTap;
  final Function(FamilyMember) onAddRelative;
  final String? highlightedMemberId;

  const TreeView({
    super.key,
    required this.root,
    required this.layout,
    required this.onMemberTap,
    required this.onAddRelative,
    this.highlightedMemberId,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate canvas size
    double maxX = 0;
    double maxY = 0;
    layout.forEach((key, node) {
      if (node.x + node.width > maxX) maxX = node.x + node.width;
      if (node.y + TreeLayoutHelper.nodeHeight > maxY) maxY = node.y + TreeLayoutHelper.nodeHeight;
    });

    return SizedBox(
      width: maxX + 100,
      height: maxY + 100,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(maxX + 100, maxY + 100),
            painter: TreeConnectorPainter(root: root, layout: layout),
          ),
          ...layout.values.map((node) {
            return AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              left: node.x,
              top: node.y,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MemberCard(
                    member: node.member,
                    onTap: () => onMemberTap(node.member),
                    onAddRelative: () => onAddRelative(node.member),
                    isHighlighted: node.member.id == highlightedMemberId,
                  ),
                  if (node.member.spouse != null) ...[
                    const SizedBox(width: TreeLayoutHelper.spouseSpacing),
                    MemberCard(
                      member: node.member.spouse!,
                      onTap: () => onMemberTap(node.member.spouse!),
                      onAddRelative: () => onAddRelative(node.member.spouse!),
                      isHighlighted: node.member.spouse!.id == highlightedMemberId,
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class TreeConnectorPainter extends CustomPainter {
  final FamilyMember root;
  final Map<String, RenderNode> layout;

  TreeConnectorPainter({required this.root, required this.layout});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    _drawConnections(canvas, paint, root);
  }

  void _drawConnections(Canvas canvas, Paint paint, FamilyMember node) {
    final parentNode = layout[node.id];
    if (parentNode == null) return;

    // Center of the parent node (or parent+spouse block)
    double parentCenterX = parentNode.x + TreeLayoutHelper.nodeWidth / 2;
    if (node.spouse != null) {
      // If spouse exists, the connection point is between them
      parentCenterX = parentNode.x + TreeLayoutHelper.nodeWidth + TreeLayoutHelper.spouseSpacing / 2;
      
      // Draw line between spouses
      canvas.drawLine(
        Offset(parentNode.x + TreeLayoutHelper.nodeWidth, parentNode.y + TreeLayoutHelper.nodeHeight / 2),
        Offset(parentNode.x + TreeLayoutHelper.nodeWidth + TreeLayoutHelper.spouseSpacing, parentNode.y + TreeLayoutHelper.nodeHeight / 2),
        paint,
      );
    }
    
    double parentBottomY = parentNode.y + TreeLayoutHelper.nodeHeight;
    if (node.spouse != null) {
      // If spouse exists, start the vertical line from the horizontal connecting line
      parentBottomY = parentNode.y + TreeLayoutHelper.nodeHeight / 2;
    }

    if (node.children.isNotEmpty) {
      // Draw vertical line down from parent
      double midY = parentNode.y + TreeLayoutHelper.nodeHeight + TreeLayoutHelper.verticalSpacing / 2;
      canvas.drawLine(
        Offset(parentCenterX, parentBottomY),
        Offset(parentCenterX, midY),
        paint,
      );

      // Draw horizontal line across children
      if (node.children.isNotEmpty) {
        double firstChildX = layout[node.children.first.id]!.x + TreeLayoutHelper.nodeWidth / 2;
        double lastChildX = layout[node.children.last.id]!.x + TreeLayoutHelper.nodeWidth / 2;
        
        // Adjust for spouse centers if children have spouses? 
        // Actually, the child node itself is the anchor.
        // But if the child has a spouse, the line should go to the child, not the center of child+spouse.
        // My layout logic centers the *block*.
        // Let's stick to connecting to the top-center of the primary member card.
        
        // Re-calculate first/last child X based on the primary member card center
        firstChildX = layout[node.children.first.id]!.x + TreeLayoutHelper.nodeWidth / 2;
        lastChildX = layout[node.children.last.id]!.x + TreeLayoutHelper.nodeWidth / 2;

        canvas.drawLine(
          Offset(firstChildX, midY),
          Offset(lastChildX, midY),
          paint,
        );

        // Draw vertical lines to each child
        for (var child in node.children) {
          final childNode = layout[child.id];
          if (childNode != null) {
            double childCenterX = childNode.x + TreeLayoutHelper.nodeWidth / 2;
            canvas.drawLine(
              Offset(childCenterX, midY),
              Offset(childCenterX, childNode.y),
              paint,
            );
            
            // Recurse
            _drawConnections(canvas, paint, child);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
