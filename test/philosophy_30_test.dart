import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/philosophy_30.dart';

void main(){
  group('Philosophy 30',(){
    test('has 30 unique questions across eight approaches',(){
      expect(philosophy30Questions,hasLength(30));
      expect(philosophy30Questions.map((q)=>q.id).toSet(),hasLength(30));
      expect(philosophyApproaches,hasLength(8));
      for(final approach in philosophyApproaches){
        expect(philosophy30Questions.where((q)=>q.approach==approach.id).length,greaterThanOrEqualTo(3));
        expect(approach.thinkers,isNotEmpty);
        expect(approach.principles,isNotEmpty);
        expect(approach.agreements,isNotEmpty);
        expect(approach.tensions,isNotEmpty);
      }
    });
    test('returns eight independent percentages and three leading currents',(){
      final result=assessPhilosophy30(List<int>.filled(30,2));
      expect(result.percentages.keys,hasLength(8));
      expect(result.percentages.values,everyElement(67));
      expect(result.leading,hasLength(3));
    });
    test('ranks a strongly endorsed approach first',(){
      final answers=philosophy30Questions.map((q)=>q.approach=='humanism'?3:0).toList();
      expect(assessPhilosophy30(answers).ranked.first.key,'humanism');
    });
    test('rejects incomplete and invalid answers',(){
      expect(()=>assessPhilosophy30(List<int>.filled(29,1)),throwsArgumentError);
      expect(()=>assessPhilosophy30([...List<int>.filled(29,1),4]),throwsArgumentError);
    });
  });
}
