@'
# Automatska migracija poziva za potpisivanje (Modernize)

Ovo uputstvo opisuje kako koristiti skriptu `replace_signers.ps1` za automatsku zamjenu starih poziva za potpisivanje XML-a s novim Modernize.SignHelper / SignAdapter pozivima.

Što radi skripta
- Traži u svim .cs datotekama (osim u Modernize folderu) i zamjenjuje najčešće obrasce:
  - OldSignHelper.SignXmlDocument(...) -> Modernize.SignAdapter.SignXmlDocument(...)
  - OldSignHelper.Sign(...) -> Modernize.SignAdapter.Sign(...)
  - XmlSigner.Sign(...) -> Modernize.SignAdapter.Sign(...)
  - i slične varijante (vidi replace_signers.ps1)
- Prije izmjene svake datoteke radi backup u istoj lokaciji s ekstenzijom `.bak` (npr. SomeFile.cs.bak).

Kako koristiti
1. Dodaj i commitaj nove datoteke:
   git add .\Modernize\SignAdapter.cs .\Modernize\upgrade\replace_signers.ps1 .\Modernize\upgrade\README_UPGRADE.md
   git commit -m "poc(modernize): add SignAdapter and replacement script"

2. Pokreni zamjenu:
   powershell -ExecutionPolicy Bypass -File .\Modernize\upgrade\replace_signers.ps1

3. Pregledaj izmjene i buildaj solution.

'@ | Set-Content -Encoding UTF8 -Path .\Modernize\upgrade\README_UPGRADE.md