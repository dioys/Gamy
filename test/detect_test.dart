import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/store.dart';

// Which lessons a module gets (Nov 30 review with the real modules on the laptop). Each wrong pick found there has
// a line here, so it can't come back.
String _book(String line, [int times = 20]) => List.filled(times, line).join('\n');

void main() {
  setUp(() => store.lang = 'en');

  test('an ADC "successive approximation register" is not numerical methods', () {
    final text = _book('The successive approximation register ADC converts the voltage. Convert 25 to binary and hexadecimal.');
    expect(topicsIn(text), contains('bases'));
  });

  test('words that only look like a lesson', () {
    expect(topicsIn(_book('A nerve impulse travels down the axon.')), isNot(contains('momentum')));
    expect(topicsIn(_book('The angular momentum quantum number l. Collision theory explains rates.')), isNot(contains('momentum')));
    expect(topicsIn(_book('Dissolve 1 mol of KCl in water.')), isNot(contains('kirchhoff')));
    expect(topicsIn(_book('Single displacement reactions swap one element.')), isNot(contains('kinematics')));
    expect(topicsIn(_book('By the product rule of exponents, a^m a^n = a^(m+n). Cell differentiation forms tissues.')),
        isNot(contains('derivatives')));
    expect(topicsIn(_book('Add the vectors and do scalar multiplication.')), isNot(contains('matrices')));
    expect(topicsIn(_book('The digital ramp is a staircase waveform, like a stairway.')), isNot(contains('stairs')));
    expect(topicsIn(_book('The intersection of the ramp waveform with the input level.')), isNot(contains('sets')));
    // Nov 30, General Physics: elasticity of materials and inelastic collisions are not economics.
    expect(topicsIn(_book('Young\'s modulus measures elasticity. In an inelastic collision energy is lost.')), isNot(contains('elasticity')));
  });

  test('the real lessons still count', () {
    expect(topicsIn(_book('Find the derivative of f using the chain rule. Use implicit differentiation.')), contains('derivatives'));
    expect(topicsIn(_book('Use conservation of momentum for the elastic collision.')), contains('momentum'));
    expect(topicsIn(_book("Use Kirchhoff's voltage law and KVL around the loop.")), contains('kirchhoff'));
    expect(topicsIn(_book('Find the price elasticity of demand. Is demand elastic or inelastic demand?')), contains('elasticity'));
  });

  test('a big book with a whole chapter on a lesson gets it; a few passing words do not', () {
    final chapter = '${_book('A Punnett square shows the offspring of a monohybrid cross.', 15)}\n${'Cells and tissues. ' * 50000}';
    expect(topicsIn(chapter), contains('genetics'));
    final passing = '${_book('Potential energy is stored energy.', 13)}\n${'Cells and tissues. ' * 50000}';
    expect(topicsIn(passing), isNot(contains('energy')));
  });
}
