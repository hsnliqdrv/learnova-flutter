import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CreditPackage {
  final int id;
  final int credits;
  final String price;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final String description;
  final bool isFree;
  final bool popular;

  CreditPackage({
    required this.id,
    required this.credits,
    required this.price,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.description,
    this.isFree = false,
    this.popular = false,
  });
}

class CreditsModal extends StatelessWidget {
  final bool isOpen;
  final int credits;
  final void Function() onClose;
  final void Function(int amount) onPurchase;
  final void Function() onWatchAd;

  CreditsModal({
    required this.onWatchAd,
    required this.isOpen,
    required this.creditsRoadmapGeneration,
    required this.creditsTaskGeneration,
    required this.credits,
    required this.onClose,
    required this.onPurchase,
  });

  final List<CreditPackage> creditPackages = [
    CreditPackage(
      id: 1,
      credits: 10,
      price: 'Watch Ad',
      icon: FontAwesomeIcons.gift,
      bgColor: Colors.green.shade100,
      iconColor: Colors.green.shade600,
      description: 'Watch an Ad to get credits for free',
      isFree: true,
    ),
    CreditPackage(
      id: 2,
      credits: 50,
      price: '\$4.99',
      icon: FontAwesomeIcons.star,
      bgColor: Colors.blue.shade100,
      iconColor: Colors.blue.shade600,
      description: 'Perfect for casual learners',
    ),
    CreditPackage(
      id: 3,
      credits: 150,
      price: '\$12.99',
      icon: FontAwesomeIcons.bolt,
      bgColor: Colors.purple.shade100,
      iconColor: Colors.purple.shade600,
      description: 'Best value for active users',
      popular: true,
    ),
    CreditPackage(
      id: 4,
      credits: 500,
      price: '\$29.99',
      icon: FontAwesomeIcons.coins,
      bgColor: Colors.yellow.shade100,
      iconColor: Colors.yellow.shade600,
      description: 'For power learners',
    ),
  ];

  var creditsRoadmapGeneration;

  var creditsTaskGeneration;

  @override
  Widget build(BuildContext context) {
    if (!isOpen) return SizedBox.shrink();

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  FaIcon(FontAwesomeIcons.coins, color: Colors.yellow.shade600),
                  SizedBox(width: 8),
                  Text('Get Credits', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Spacer(),
                  IconButton(icon: Icon(Icons.close), onPressed: onClose),
                ],
              ),
              SizedBox(height: 16),

              // Current Balance
              Card(
                color: Colors.yellow.shade50,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      FaIcon(FontAwesomeIcons.coins, color: Colors.yellow.shade600),
                      SizedBox(width: 8),
                      Text('$credits Credits', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),

              // Credit Usage Info
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('How Credits Work', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            FaIcon(FontAwesomeIcons.checkCircle, color: Colors.blue.shade600, size: 18),
                            SizedBox(width: 6),
                            Text('AI Roadmap Generation: $creditsRoadmapGeneration credits'),
                          ],
                        ),
                        Row(
                          children: [
                            FaIcon(FontAwesomeIcons.checkCircle, color: Colors.blue.shade600, size: 18),
                            SizedBox(width: 6),
                            Text('AI Task Generation: $creditsTaskGeneration credits'),
                          ],
                        ),
                        Row(
                          children: [
                            FaIcon(FontAwesomeIcons.checkCircle, color: Colors.blue.shade600, size: 18),
                            SizedBox(width: 6),
                            Text('Manual roadmaps are free!'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),

              // Credit Packages
              Text('Choose a Package', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 8),
              Column(
                children: creditPackages.map((pkg) {
                  return GestureDetector(
                    onTap: () => pkg.isFree ? onWatchAd() : onPurchase(pkg.credits),
                    child: Stack(
                      children: [
                        Card(
                          elevation: 3,
                          margin: EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: pkg.bgColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: FaIcon(pkg.icon, color: pkg.iconColor),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text('${pkg.credits} Credits', style: TextStyle(fontSize: 16)),
                                          if (pkg.isFree)
                                            Container(
                                              margin: EdgeInsets.only(left: 6),
                                              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text('FREE', style: TextStyle(color: Colors.green.shade600, fontSize: 10)),
                                            ),
                                        ],
                                      ),
                                      SizedBox(height: 4),
                                      Text(pkg.description, style: TextStyle(color: Colors.grey.shade700)),
                                    ],
                                  ),
                                ),
                                Text(pkg.price, style: TextStyle(color: Colors.indigo.shade600)),
                              ],
                            ),
                          ),
                        ),
                        if (pkg.popular)
                          Positioned(
                            right: 0,
                            top: -4,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade600,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('Most Popular', style: TextStyle(color: Colors.white, fontSize: 10)),
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
