import 'package:material_ui/material_ui.dart';

// Big Logo
class PveWelcomePageLogo extends StatelessWidget {
  const PveWelcomePageLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints viewportConstraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: viewportConstraints.maxHeight,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 160,
                        maxHeight: 180,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 30.0),
                        child: Image.asset(
                          'assets/images/Proxmox-logo-symbol-white-orange.png',
                          alignment: Alignment.center,
                        ),
                      ),
                    ),
                    const FittedBox(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'Proxmox Virtual Environment',
                          style: TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
