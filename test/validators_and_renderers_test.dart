import 'package:flutter_test/flutter_test.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/utils/renderers.dart';
import 'package:pve_flutter_frontend/utils/validators.dart';

void main() {
  group('Validators', () {
    test('isValidDnsName validates hostnames and FQDNs', () {
      expect(Validators.isValidDnsName('pve1'), isTrue);
      expect(Validators.isValidDnsName('pve-node-1.example.com'), isTrue);
      expect(Validators.isValidDnsName('a.b.c'), isTrue);

      expect(Validators.isValidDnsName(''), isFalse);
      expect(Validators.isValidDnsName('-invalid.example.com'), isFalse);
      expect(Validators.isValidDnsName('invalid-.example.com'), isFalse);
      expect(Validators.isValidDnsName('foo..bar'), isFalse);
      expect(Validators.isValidDnsName(r'foo\.bar'), isFalse);
    });

    test('isValidIPV4 validates IPv4 addresses', () {
      expect(Validators.isValidIPV4('192.168.1.10'), isTrue);
      expect(Validators.isValidIPV4('0.0.0.0'), isTrue);
      expect(Validators.isValidIPV4('255.255.255.255'), isTrue);

      expect(Validators.isValidIPV4('256.1.1.1'), isFalse);
      expect(Validators.isValidIPV4('192.168.1'), isFalse);
      expect(Validators.isValidIPV4('not-an-ip'), isFalse);
    });

    test('isValidEmail validates basic email addresses', () {
      expect(Validators.isValidEmail('admin@proxmox.com'), isTrue);
      expect(Validators.isValidEmail('not-an-email'), isFalse);
    });
  });

  group('Renderers', () {
    test('formatSize formats binary byte units', () {
      expect(Renderers.formatSize(null), 'NaN');
      expect(Renderers.formatSize(512), '512 B');
      expect(Renderers.formatSize(1024), '1.00 KiB');
      expect(Renderers.formatSize(1024 * 1024 * 1.5), '1.50 MiB');
      expect(Renderers.formatSize(1024 * 1024 * 1024 * 2), '2.00 GiB');
    });

    test('renderDuration formats hours and days', () {
      expect(
        Renderers.renderDuration(
            const Duration(hours: 2, minutes: 5, seconds: 9)),
        '02:05:09',
      );
      expect(
        Renderers.renderDuration(
            const Duration(days: 3, hours: 12, minutes: 34, seconds: 56)),
        '3d 12:34:56',
      );
    });

    test('renderSupportLevel maps known levels and falls back', () {
      expect(Renderers.renderSupportLevel('c'), 'Community');
      expect(Renderers.renderSupportLevel('b'), 'Basic');
      expect(Renderers.renderSupportLevel('s'), 'Standard');
      expect(Renderers.renderSupportLevel('p'), 'Premium');
      expect(Renderers.renderSupportLevel(null), 'no support');
      expect(Renderers.renderSupportLevel('x'), 'no support');
    });

    test('renderStorageContent strips storage prefix', () {
      final item = PveNodesStorageContentModel(
        (b) => b..volid = 'local:backup/vzdump-qemu-100.vma.zst',
      );
      expect(
        Renderers.renderStorageContent(item),
        'vzdump-qemu-100.vma.zst',
      );
    });
  });
}
