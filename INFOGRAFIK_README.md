# Team Terraformers – Cloud Infographic Projekt

**Teammitglieder:** Sodbilegt, Tumennast
**Thema:** Infrastructure as Code (IaC) mit Terraform
**Modul:** Cloud Computing – Projektarbeit Infografik

---

## Rollenverteilung im Team

| Rolle | Verantwortlich |
|---|---|
| Recherche & wissenschaftliche Quellen | Sodbilegt Barsbold |
| Grafische Umsetzung der Infografik | Tumennast Tumurbaatar |
| Begleittext & Präsentation | Sodbilegt Barsbold & Tumennast Tumurbaatar (gemeinsam) |
| GitLab-Workflow & Repository-Pflege | Tumennast Tumurbaatar |

---

## Aufgabe #1 – Was ist eine Infografik?

### Definition
Eine **Infografik** ist eine zielgerichtete visuelle Darstellung, die Daten, Konzepte und Zusammenhänge mithilfe von Icons, Illustrationen, Diagrammen und knappem Text in einem einzigen, in sich geschlossenen Bild vermittelt. Sie soll komplexe Sachverhalte schnell erfassbar, klar strukturiert und ansprechend transportieren (Venngage, 2024; punktweiss, 2023).

### Abgrenzung zu verwandten Formaten
- **Datenvisualisierung** ist der Oberbegriff – jede Infografik ist eine Form der Datenvisualisierung, aber nicht jede Datenvisualisierung (z. B. ein einzelnes Balkendiagramm) ist eine Infografik. Infografiken kombinieren mehrere Visualisierungen zu einer Erzählung.
- **Wissenschaftliches Poster** ist umfangreicher, folgt einem festen IMRaD-Schema (Introduction, Methods, Results, Discussion) und unterstützt eine mündliche Präsentation in Postersessions (HTW Berlin, 2024). Infografiken sind kürzer, narrativer und stehen für sich allein.
- **Präsentation** läuft sequenziell über mehrere Folien und ist auf einen Sprecher angewiesen; eine Infografik vermittelt ihre Kernbotschaft auf einen Blick und ohne Vortrag.

### Merkmale einer „wissenschaftlichen" Infografik
Wissenschaftlich wird eine Infografik durch (1) belegte, zitierbare **Quellen**, (2) **korrekte Daten** mit Skalen, Einheiten und Bezugszeitraum, (3) ein ausgewogenes Verhältnis von **Text und Visualisierung** sowie (4) Designprinzipien wie Tuftes *data-ink ratio*, klare visuelle Hierarchie und Minimalismus (eCampus Ontario, 2023; Tableau, 2024). Konsistenz, Genauigkeit und Klarheit gelten als die drei Kernprinzipien.

### Ziel im Cloud Computing
Im Cloud-/IT-Umfeld sind Themen oft abstrakt (verteilte Systeme, automatisierte Prozesse, mehrstufige Workflows). Eine Infografik ist hier geeignet, wenn ein Konzept in **einem Bild** vermittelt werden soll – etwa der Terraform-Workflow oder das Zusammenspiel von Provider, State und Ressourcen. Sie ergänzt Whitepapers und Dokumentation als didaktisches Einstiegsmedium.

---

## Aufgabe #2 – Auswahl & Begründung der Software

**Gewähltes Tool: Canva.**

Canva wurde gewählt, weil es browserbasiert läuft und damit ohne Installation auf jedem Rechner im Team verfügbar ist. Die Plattform bietet eine große Bibliothek an wissenschaftlich verwendbaren Infografik-Vorlagen, Icons und Illustrationen, was die grafische Umsetzung deutlich beschleunigt. Die **Echtzeit-Kollaboration** mit Kommentaren erlaubt es Sodbilegt und Tumennast, parallel zu arbeiten und Feedback direkt im Dokument zu hinterlassen. Canva exportiert nativ in **PDF und PNG** mit hoher Auflösung (über 1500 × 2000 px), was die formale Abgabevorgabe erfüllt. Im Vergleich zu Figma ist die Lernkurve flacher; im Vergleich zu PowerPoint ist die Designfreiheit deutlich größer. **Herausforderungen** sehen wir bei der konsistenten Typografie über alle Sektionen hinweg, bei der Einbindung exakter technischer Diagramme (Workflow-Pfeile, State-Beziehungen) sowie beim Versionsmanagement – Canva ersetzt keinen Git-Workflow. Wir lösen das, indem wir Zwischenstände als PNG exportieren und in **GitLab (main)** committen. Die Aufgabenverteilung erfolgt über GitLab-Issues, Feedback über Merge-Request-Kommentare; finales Layout wird in einer gemeinsamen Review-Session abgestimmt.

---

## Verwendete Quellen (Auswahl)

1. eCampus Ontario (2023). *Infographics – Principles of Scientific Communication*. https://ecampusontario.pressbooks.pub/scientificcommunication/chapter/infographics/
2. Tableau (2024). *Handbuch zur Datenvisualisierung*. https://www.tableau.com/de-de/learn/articles/data-visualization
3. punktweiss (2023). *Infografik, Datenvisualisierung und wissenschaftliche Grafik*. https://www.punktweiss.de/infografik-datenvisualisierung-wissenschaftliche-grafik
4. HashiCorp (2024). *What is Infrastructure as Code with Terraform?* https://developer.hashicorp.com/terraform/tutorials/aws-get-started/infrastructure-as-code
5. AWS Prescriptive Guidance (2024). *Using Terraform as an IaC tool for the AWS Cloud*. https://docs.aws.amazon.com/prescriptive-guidance/latest/choose-iac-tool/terraform.html
6. Computer Weekly (2024). *Was ist Infrastructure as Code (IaC)?* https://www.computerweekly.com/de/definition/Infrastructure-as-Code-IAC
