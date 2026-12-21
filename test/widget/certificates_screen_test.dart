import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_profile/common/api/certificates_webclient.dart';
import 'package:flutter_profile/common/bloc/certificatesBloc/certificates_bloc.dart';
import 'package:flutter_profile/common/models/certificate.dart';
import 'package:flutter_profile/common/util/connectivity_util.dart';
import 'package:flutter_profile/l10n/app_localizations.dart';
import 'package:flutter_profile/screens/CertificatesScreen/certificates_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockCertificatesWebClient extends Mock implements CertificatesWebClient {}

void main() {
  testWidgets(
    'search keeps expanded details attached to the matching certificate',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 1200);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final webClient = MockCertificatesWebClient();
      final certificates = [
        Certificate(
          id: 'first',
          course: 'First course',
          institution: 'First institution',
          description: 'First certificate description',
          credentialUrl: 'https://example.com/first',
          date: '2020-03-04',
          duration: '10',
        ),
        Certificate(
          id: 'second',
          course: 'Second course',
          institution: 'Second institution',
          description: 'Second certificate description',
          credentialUrl: 'https://example.com/second',
          date: '2021-08-09',
          duration: '20',
        ),
      ];
      when(() => webClient.watchCertificates())
          .thenAnswer((_) => Stream.value(certificates));
      final connectivityUtil = ConnectivityUtil(
        connectedStream: Stream<bool>.value(true),
      );
      final bloc = CertificatesBloc(
        webClient: webClient,
        connectivityUtil: connectivityUtil,
      );
      addTearDown(() async {
        await bloc.close();
        connectivityUtil.dispose();
      });

      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: CertificatesScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'First certificate description',
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('First course'));
      await tester.pumpAndSettle();

      expect(find.text('First certificate description'), findsNWidgets(2));
      expect(find.text('04/03/2020'), findsOneWidget);
      expect(find.text('10h'), findsOneWidget);
      expect(find.text('Second certificate description'), findsNothing);
      expect(find.text('09/08/2021'), findsNothing);
      expect(find.text('20h'), findsNothing);
    },
  );
}
