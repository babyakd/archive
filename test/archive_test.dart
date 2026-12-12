import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:test/test.dart';

void main() {
  test('CompressionType keeps the indexes of 4.5.1', () {
    expect(CompressionType.values.map((t) => t.name),
        ['none', 'deflate', 'bzip2', 'zstd', 'lzma', 'xz']);
  });

  group('archive', () {
    test('replace existing file', () {
      final archive = Archive();
      archive.addFile(ArchiveFile.bytes("a", Uint8List.fromList([0])));
      archive.addFile(ArchiveFile.bytes("b", Uint8List.fromList([1])));
      archive.addFile(ArchiveFile.bytes("c", Uint8List.fromList([2])));

      archive.addFile(ArchiveFile.bytes("b", Uint8List.fromList([3])));

      archive.addFile(
          ArchiveFile.bytes("陳大文_1_test.png", Uint8List.fromList([4])));

      expect(archive.length, 4);
      expect(archive[0].name, "a");
      expect(archive[1].name, "b");
      expect(archive[2].name, "c");
      expect(archive[3].name, "陳大文_1_test.png");

      expect(archive[0].getContent()!.readByte(), 0);
      expect(archive[1].getContent()!.readByte(), 3);
      expect(archive[2].getContent()!.readByte(), 2);
      expect(archive[3].getContent()!.readByte(), 4);
    });

    test('modifyAtIndex replaces the name used by add and removeFile', () {
      final original = ArchiveFile.string('old.txt', 'old');
      final archive = Archive()..add(original);
      final replacement = ArchiveFile.string('new.txt', 'new');
      archive.modifyAtIndex(0, replacement);

      expect(archive.find('old.txt'), isNull);
      expect(archive.find('new.txt'), same(replacement));

      final updated = ArchiveFile.string('new.txt', 'updated');
      archive.add(updated);
      expect(archive.single, same(updated));
      archive.removeFile(updated);
      expect(archive, isEmpty);
    });

    test('modifyAtIndex updates an entry renamed in place', () {
      final entry = ArchiveFile.string('old.txt', 'text');
      final archive = Archive()..add(entry);
      archive.modifyAtIndex(0, entry..name = 'new.txt');

      expect(archive.find('old.txt'), isNull);
      expect(archive.find('new.txt'), same(entry));
    });

    test('modifyAtIndex restores lookup after a temporary name collision', () {
      final other = ArchiveFile.string('b', 'other');
      final archive = Archive()
        ..add(ArchiveFile.string('a', 'first'))
        ..add(other);
      archive.modifyAtIndex(0, ArchiveFile.string('b', 'temporary'));
      archive.modifyAtIndex(0, ArchiveFile.string('c', 'final'));

      expect(archive.find('b'), same(other));
      final updated = ArchiveFile.string('b', 'updated');
      archive.add(updated);
      expect(archive.length, 2);
      expect(archive[1], same(updated));
    });

    test('indexed assignment tracks an in-place name collision', () {
      final first = ArchiveFile.string('a', 'first');
      final other = ArchiveFile.string('b', 'other');
      final archive = Archive()
        ..add(first)
        ..add(other)
        ..add(ArchiveFile.string('d', 'unrelated'));

      archive[0] = first..name = 'b';
      expect(archive.find('b'), same(first));
      archive[2] = ArchiveFile.string('e', 'changed');
      expect(archive.find('b'), same(first));
      archive[0] = first..name = 'c';
      expect(archive.find('b'), same(other));
    });

    test('clear', () {
      final archive = Archive();
      archive.addFile(ArchiveFile.bytes("a", Uint8List.fromList([0])));
      archive.addFile(ArchiveFile.bytes("b", Uint8List.fromList([1])));
      archive.addFile(ArchiveFile.bytes("c", Uint8List.fromList([2])));
      archive.clearSync();
      expect(archive.length, 0);
    });

    test('remove file', () {
      final archive = Archive();
      final file1 = ArchiveFile.bytes("a", Uint8List.fromList([0]));
      final file2 = ArchiveFile.bytes("b", Uint8List.fromList([1]));
      archive.addFile(file1);
      archive.addFile(file2);
      expect(archive.length, 2);
      archive.removeFile(file1);
      expect(archive.length, 1);
      expect(archive[0].name, "b");
      expect(archive[0].getContent()!.readByte(), 1);
      archive.removeFile(file2);
      expect(archive.length, 0);
    });

    test('remove file at index', () {
      final archive = Archive();
      archive.addFile(ArchiveFile.bytes("a", Uint8List.fromList([0])));
      archive.addFile(ArchiveFile.bytes("b", Uint8List.fromList([1])));
      archive.removeAt(0);
      expect(archive.length, 1);
      expect(archive[0].name, "b");
      expect(archive[0].getContent()!.readByte(), 1);
      archive.removeAt(0);
      expect(archive.length, 0);
    });
  });
}
