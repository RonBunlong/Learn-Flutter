import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class KhqrProfessionalSheet extends StatelessWidget {
  final double amount;
  final String qrString;

  const KhqrProfessionalSheet({
    super.key,
    required this.amount,
    required this.qrString,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Color(0xFF003D40), // Dark Teal background
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Close Button
          Positioned(
            right: 16,
            top: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.2),
                child: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              
              // --- The Payment Card ---
              Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  // White Background Card
                  Container(
                    width: 320,
                    margin: const EdgeInsets.only(top: 40),
                    padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "VibeBuy Store",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Scan to Pay",
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 15),

                        // Inner QR Container
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              // Red Header
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE61D2B),
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                                ),
                                child: const Center(
                                  child: Text(
                                    "KHQR",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                ),
                              ),
                              
                              // Price (Displaying what user pays)
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  // Note: Use appropriate currency symbol based on logic
                                  "\$ ${amount.toStringAsFixed(2)}",
                                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                                ),
                              ),

                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: DottedLine(dashColor: Colors.grey),
                              ),

                              // QR Code Rendered from API String
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: QrImageView(
                                  data: qrString, // <--- USING API DATA
                                  version: QrVersions.auto,
                                  size: 200,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Logos
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildLogo(Colors.blue[900]!, "ABA"),
                            const SizedBox(width: 10),
                            _buildLogo(const Color(0xFFE61D2B), "KHQR"),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Floating Store Icon
                  Positioned(
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.cyan[50],
                        child: const Icon(Icons.storefront, color: Colors.cyan, size: 30),
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Confirm Button
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(context, true), // Return TRUE
                    child: const Text("I Have Paid", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(Color color, String text) {
    return Container(
      height: 24, width: 40,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      alignment: Alignment.center,
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}