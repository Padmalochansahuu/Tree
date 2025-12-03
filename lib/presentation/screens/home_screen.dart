import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_saver/file_saver.dart';

import '../../data/models/family_member.dart';
import '../../utils/tree_layout_helper.dart';
import '../../core/constants/colors.dart';
import '../widgets/tree_view.dart';
import '../widgets/add_member_dialog.dart';
import '../widgets/grid_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FamilyMember? _root;
  Map<String, RenderNode> _layout = {};
  final TreeLayoutHelper _layoutHelper = TreeLayoutHelper();
  final TransformationController _transformationController = TransformationController();
  final ScreenshotController _screenshotController = ScreenshotController();
  final TextEditingController _searchController = TextEditingController();
  String? _highlightedId;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Initial dummy data or empty
    // _root = _getDummyData();
    // _recalculateLayout();
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _highlightedId = null;
      });
      return;
    }

    String? foundId;
    // Search in layout values
    for (var node in _layout.values) {
      if (node.member.name.toLowerCase().contains(query.toLowerCase())) {
        foundId = node.member.id;
        break;
      }
      if (node.member.spouse != null && 
          node.member.spouse!.name.toLowerCase().contains(query.toLowerCase())) {
        foundId = node.member.spouse!.id;
        break;
      }
    }

    if (foundId != null) {
      setState(() {
        _highlightedId = foundId;
      });
      
      // Center on the found node
      // We need to find the RenderNode that contains this ID
      RenderNode? targetNode;
      if (_layout.containsKey(foundId)) {
        targetNode = _layout[foundId];
      } else {
        // It might be a spouse, find the primary node
        for (var node in _layout.values) {
          if (node.member.spouse?.id == foundId) {
            targetNode = node;
            break;
          }
        }
      }

      if (targetNode != null) {
        // Calculate position to center
        // This is a bit complex with InteractiveViewer matrix
        // For now, just highlighting is good enough as per requirements "Search/filter functionality"
      }
    } else {
      setState(() {
        _highlightedId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member not found')),
      );
    }
  }


  void _recalculateLayout() {
    if (_root != null) {
      setState(() {
        _layout = _layoutHelper.calculateTreeLayout(_root!);
      });
    }
  }

  FamilyMember _getDummyData() {
    return FamilyMember(
        id: "1",
        name: "Jivrambhai",
        gender: "Male",
        relation: "Father",
        mobile: "1234567890",
        profilePicture: "test",
        spouse: FamilyMember(
            id: "2",
            name: "Santaben",
            gender: "Female",
            relation: "Mother",
            mobile: "9925880172",
            profilePicture: "test"
        ),
        children: [
            FamilyMember(
                id: "3",
                name: "Deepakbhai",
                gender: "Male",
                relation: "Son",
                spouse: FamilyMember(
                    id: "5",
                    name: "Kundanben",
                    gender: "Female",
                    relation: "Mother",
                    mobile: "9925880172",
                    profilePicture: "test"
                ),
                children: [
                    FamilyMember(
                        id: "6",
                        name: "Sandeep",
                        gender: "Male",
                        relation: "Son",
                        profilePicture: "test",
                    ),
                    FamilyMember(
                        id: "7",
                        name: "Sweeta",
                        gender: "Female",
                        relation: "Daughter",
                        profilePicture: "test",
                    )
                ]
            ),
        ]
    );
  }

  void _showAddRootDialog() async {
    final newMember = await showDialog<FamilyMember>(
      context: context,
      builder: (context) => const AddMemberDialog(isRoot: true),
    );

    if (newMember != null) {
      setState(() {
        _root = newMember;
        _recalculateLayout();
      });
    }
  }

  void _onMemberTap(FamilyMember member) async {
    // Edit member
    final updatedMember = await showDialog<FamilyMember>(
      context: context,
      builder: (context) => AddMemberDialog(
        memberToEdit: member,
        onDelete: () {
          Navigator.pop(context); // Close the edit dialog
          _deleteMember(member); // Trigger delete confirmation
        },
      ),
    );

    if (updatedMember != null) {
      setState(() {
        // We need to find and replace the member in the tree
        // Since we don't have a flat list, we have to traverse or use the object reference if it's mutable.
        // Our model is mutable.
        member.name = updatedMember.name;
        member.gender = updatedMember.gender;
        member.relation = updatedMember.relation;
        member.mobile = updatedMember.mobile;
        // Don't replace children/spouse references here, just data
        _recalculateLayout();
      });
    }
  }

  void _onAddRelative(FamilyMember member) {
    final primaryNode = _findPrimaryNode(member);
    if (primaryNode == null) return; // Should not happen

    final parentNode = _findParent(primaryNode);
    final isRoot = primaryNode == _root;

    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Add Parent (Only if Root)
          if (isRoot)
            ListTile(
              leading: const Icon(Icons.arrow_upward),
              title: const Text('Add Parent'),
              onTap: () {
                Navigator.pop(context);
                _addParentToRoot();
              },
            ),

          // 2. Add Spouse (If not already married)
          if (primaryNode.spouse == null)
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Add Spouse'),
              onTap: () {
                Navigator.pop(context);
                _addSpouse(primaryNode);
              },
            ),

          // 3. Add Sibling (If parent exists)
          if (parentNode != null)
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Add Sibling'),
              onTap: () {
                Navigator.pop(context);
                _addChild(parentNode); // Adding child to parent = Sibling
              },
            ),

          // 4. Add Child
          ListTile(
            leading: const Icon(Icons.child_care),
            title: const Text('Add Child'),
            onTap: () {
              Navigator.pop(context);
              _addChild(primaryNode);
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete Member', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _deleteMember(member);
            },
          ),
        ],
      ),
    );
  }

  void _addParentToRoot() async {
    if (_root == null) return;
    
    // We are creating a new Root. The current _root will become a child of this new Root.
    // We need to ask for the new Root's details.
    // We can reuse AddMemberDialog, maybe passing 'child' as _root to infer relation?
    // Or just generic "Add Root" mode.
    
    final newRoot = await showDialog<FamilyMember>(
      context: context,
      builder: (context) => const AddMemberDialog(isRoot: true),
    );

    if (newRoot != null) {
      setState(() {
        // The current root becomes a child of the new root
        // We might want to update the relation of the old root to be 'Son'/'Daughter' of new root?
        // Or just keep it as is.
        
        newRoot.children.add(_root!);
        _root = newRoot;
        _recalculateLayout();
      });
    }
  }

  void _addSpouse(FamilyMember primaryMember) async {
    final spouse = await showDialog<FamilyMember>(
      context: context,
      builder: (context) => AddMemberDialog(spouseTo: primaryMember),
    );

    if (spouse != null) {
      setState(() {
        // Set reciprocal relationship
        primaryMember.spouse = spouse;
        spouse.spouse = primaryMember;
        _recalculateLayout();
      });
    }
  }

  void _addChild(FamilyMember primaryMember) async {
    final child = await showDialog<FamilyMember>(
      context: context,
      builder: (context) => AddMemberDialog(parent: primaryMember),
    );

    if (child != null) {
      setState(() {
        primaryMember.children.add(child);
        _recalculateLayout();
      });
    }
  }

  // Helper to find the primary node (the one in the tree structure)
  // If 'member' is a spouse, returns their partner.
  // If 'member' is a child/root, returns 'member'.
  FamilyMember? _findPrimaryNode(FamilyMember target) {
    if (_root == null) return null;
    return _findPrimaryRecursive(_root!, target);
  }

  FamilyMember? _findPrimaryRecursive(FamilyMember current, FamilyMember target) {
    // If current is the target, it's the primary
    if (current == target) return current;
    // If current's spouse is the target, current is the primary
    if (current.spouse == target) return current;
    
    for (var child in current.children) {
      final found = _findPrimaryRecursive(child, target);
      if (found != null) return found;
    }
    return null;
  }

  FamilyMember? _findParent(FamilyMember child) {
    if (_root == null) return null;
    return _findParentRecursive(_root!, child);
  }

  FamilyMember? _findParentRecursive(FamilyMember current, FamilyMember target) {
    if (current.children.contains(target)) return current;
    
    for (var node in current.children) {
      final found = _findParentRecursive(node, target);
      if (found != null) return found;
    }
    return null;
  }

  void _deleteMember(FamilyMember member) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Member'),
        content: Text('Are you sure you want to delete ${member.name}? This will also remove all their descendants.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _performDelete(member);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _performDelete(FamilyMember member) {
    if (member == _root) {
      setState(() {
        _root = null;
        _layout.clear();
      });
      return;
    }
    
    // Helper to remove node
    bool removeNode(FamilyMember parent, FamilyMember target) {
      if (parent.spouse == target) {
        parent.spouse = null;
        return true;
      }
      if (parent.children.contains(target)) {
        parent.children.remove(target);
        return true;
      }
      for (var child in parent.children) {
        if (removeNode(child, target)) return true;
      }
      return false;
    }

    setState(() {
      if (_root != null) {
        removeNode(_root!, member);
        _recalculateLayout();
      }
    });
  }

  Future<void> _importJson() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null) {
        String content;
        if (kIsWeb) {
          final bytes = result.files.single.bytes;
          if (bytes != null) {
            content = utf8.decode(bytes);
          } else {
            throw Exception("Failed to read file content on web");
          }
        } else {
          File file = File(result.files.single.path!);
          content = await file.readAsString();
        }
        
        Map<String, dynamic> json = jsonDecode(content);
        setState(() {
          _root = FamilyMember.fromJson(json);
          _recalculateLayout();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error importing JSON: $e')),
      );
    }
  }

  Future<void> _exportJson() async {
    if (_root == null) return;
    try {
      String json = jsonEncode(_root!.toJson());
      
      if (kIsWeb) {
        await FileSaver.instance.saveFile(
          name: 'family_tree_${DateTime.now().millisecondsSinceEpoch}.json',
          bytes: utf8.encode(json),
          mimeType: MimeType.json,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('JSON downloaded')),
        );
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/family_tree_${DateTime.now().millisecondsSinceEpoch}.json');
        await file.writeAsString(json);
        
        // Share or show location
        Share.shareXFiles([XFile(file.path)], text: 'Family Tree JSON');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting JSON: $e')),
      );
    }
  }

  Future<void> _exportImage() async {
    if (_root == null) return;
    try {
      final image = await _screenshotController.capture();
      if (image != null) {
        if (kIsWeb) {
          await FileSaver.instance.saveFile(
            name: 'family_tree.png',
            bytes: image,
            mimeType: MimeType.png,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image downloaded')),
          );
        } else {
          final directory = await getApplicationDocumentsDirectory();
          final file = File('${directory.path}/family_tree.png');
          await file.writeAsBytes(image);
          Share.shareXFiles([XFile(file.path)], text: 'Family Tree Image');
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting Image: $e')),
      );
    }
  }

  void _toggleOrientation() {
    if (MediaQuery.of(context).orientation == Orientation.portrait) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching 
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search member...',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey),
              ),
              style: const TextStyle(color: Colors.black),
              onSubmitted: _performSearch,
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'asset/icon/logo.png', 
                  height: MediaQuery.of(context).size.width < 600 ? 24 : 30, 
                  errorBuilder: (_,__,___) => const Icon(Icons.family_restroom)
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Family Tree',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width < 600 ? 16 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  _highlightedId = null;
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          if (!_isSearching) ...[
            if (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
              IconButton(
                icon: const Icon(Icons.screen_rotation),
                onPressed: _toggleOrientation,
                tooltip: 'Rotate Screen',
              ),
            // Show these only if there is enough space, otherwise move to popup
            // For simplicity and mobile-first, we'll keep "Add" visible and move others to a menu
            IconButton(icon: const Icon(Icons.add), onPressed: _showAddRootDialog, tooltip: 'New Tree'),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'import':
                    _importJson();
                    break;
                  case 'export_json':
                    _exportJson();
                    break;
                  case 'export_image':
                    _exportImage();
                    break;
                }
              },
              itemBuilder: (BuildContext context) {
                return [
                  const PopupMenuItem(
                    value: 'import',
                    child: Row(children: [Icon(Icons.upload_file, color: Colors.grey), SizedBox(width: 8), Text('Import JSON')]),
                  ),
                  const PopupMenuItem(
                    value: 'export_json',
                    child: Row(children: [Icon(Icons.download, color: Colors.grey), SizedBox(width: 8), Text('Export JSON')]),
                  ),
                  const PopupMenuItem(
                    value: 'export_image',
                    child: Row(children: [Icon(Icons.image, color: Colors.grey), SizedBox(width: 8), Text('Export Image')]),
                  ),
                ];
              },
            ),
          ],
        ],
      ),
      body: _root == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No Family Tree Created'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _showAddRootDialog,
                    child: const Text('Create New Tree'),
                  ),
                  TextButton(
                    onPressed: () {
                        setState(() {
                            _root = _getDummyData();
                            _recalculateLayout();
                        });
                    }, 
                    child: const Text("Load Demo Data")
                  )
                ],
              ),
            )
          : Screenshot(
              controller: _screenshotController,
              child: Container(
                color: AppColors.background, // Background for screenshot
                child: SafeArea( // Added SafeArea for mobile notches
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    boundaryMargin: const EdgeInsets.all(double.infinity),
                    minScale: 0.1,
                    maxScale: 4.0,
                    constrained: false, // Allow infinite scrolling
                    child: Padding(
                      padding: const EdgeInsets.all(100.0),
                      child: GridBackground(
                        child: TreeView(
                          root: _root!,
                          layout: _layout,
                          onMemberTap: _onMemberTap,
                          onAddRelative: _onAddRelative,
                          highlightedMemberId: _highlightedId,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      floatingActionButton: _root != null ? Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "zoomIn",
            mini: true,
            onPressed: () {
              _transformationController.value = _transformationController.value.scaled(1.2);
            },
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "zoomOut",
            mini: true,
            onPressed: () {
              _transformationController.value = _transformationController.value.scaled(0.8);
            },
            child: const Icon(Icons.remove),
          ),
        ],
      ) : null,
    );
  }
}
