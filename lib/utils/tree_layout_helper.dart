import '../data/models/family_member.dart';

class RenderNode {
  final FamilyMember member;
  final double x;
  final double y;
  final double width; // Width of the node itself (including spouse)
  final double subtreeWidth; // Width of the entire subtree

  RenderNode({
    required this.member,
    required this.x,
    required this.y,
    required this.width,
    required this.subtreeWidth,
  });
}

class TreeLayoutHelper {
  static const double nodeWidth = 180.0; // Updated to match MemberCard width
  static const double nodeHeight = 80.0; // Updated to match MemberCard height
  static const double horizontalSpacing = 50.0;
  static const double verticalSpacing = 100.0;
  static const double spouseSpacing = 20.0; // Reverted spacing

  // Map to store calculated positions
  final Map<String, RenderNode> _layout = {};

  Map<String, RenderNode> calculateTreeLayout(FamilyMember root) {
    _layout.clear();
    _calculateSubtreeWidth(root);
    _assignPositions(root, 0, 0);
    return _layout;
  }

  // Step 1: Calculate width of each subtree
  double _calculateSubtreeWidth(FamilyMember node) {
    double myWidth = nodeWidth;
    if (node.spouse != null) {
      myWidth += spouseSpacing + nodeWidth;
    }

    if (node.children.isEmpty) {
      _layout[node.id] = RenderNode(
        member: node,
        x: 0,
        y: 0,
        width: myWidth,
        subtreeWidth: myWidth,
      );
      return myWidth;
    }

    double childrenWidth = 0;
    for (var child in node.children) {
      childrenWidth += _calculateSubtreeWidth(child);
    }
    // Add spacing between children
    if (node.children.length > 1) {
      childrenWidth += (node.children.length - 1) * horizontalSpacing;
    }

    double totalWidth = myWidth > childrenWidth ? myWidth : childrenWidth;

    _layout[node.id] = RenderNode(
      member: node,
      x: 0,
      y: 0,
      width: myWidth,
      subtreeWidth: totalWidth,
    );

    return totalWidth;
  }

  // Step 2: Assign positions
  void _assignPositions(FamilyMember node, double x, double y) {
    RenderNode? renderNode = _layout[node.id];
    if (renderNode == null) return;

    // Update position
    // We want to center the node within its allocated subtree width
    // The 'x' passed in is the left boundary of the area allocated for this subtree
    
    double myActualWidth = renderNode.width;
    double mySubtreeWidth = renderNode.subtreeWidth;
    
    // Center the node relative to its subtree
    double nodeX = x + (mySubtreeWidth - myActualWidth) / 2;
    
    _layout[node.id] = RenderNode(
      member: node,
      x: nodeX,
      y: y,
      width: myActualWidth,
      subtreeWidth: mySubtreeWidth,
    );

    // Position children
    if (node.children.isNotEmpty) {
      double currentChildX = x;
      // If children total width is less than parent width, we need to center the block of children
      double childrenTotalWidth = 0;
      for (var child in node.children) {
        childrenTotalWidth += _layout[child.id]!.subtreeWidth;
      }
      childrenTotalWidth += (node.children.length - 1) * horizontalSpacing;
      
      if (childrenTotalWidth < mySubtreeWidth) {
         currentChildX += (mySubtreeWidth - childrenTotalWidth) / 2;
      }

      for (var child in node.children) {
        _assignPositions(child, currentChildX, y + nodeHeight + verticalSpacing);
        currentChildX += _layout[child.id]!.subtreeWidth + horizontalSpacing;
      }
    }
  }
}
