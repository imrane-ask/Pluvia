# PLUVIA mechanical design

The supplied archive contains a master STEP assembly and four standalone backup STEP models. Binary model upload is pending.

Open `SMART_DRAIN_FINAL/01_OUVRIR_CE_FICHIER.step` as an assembly, not a multibody part. Save as SMART_DRAIN_FINAL.SLDASM with referenced parts alongside it. The master contains common infrastructure and four state subassemblies. Create four configurations in ConfigurationManager; keep the common infrastructure active and suppress the three unused states in each configuration.

| Configuration | Common | Normal | Blockage | Heavy rain | Critical reserve |
|---|---|---|---|---|---|
| 01_NORMAL | Active | Active | Suppressed | Suppressed | Suppressed |
| 02_BOUCHON | Active | Suppressed | Active | Suppressed | Suppressed |
| 03_PLUIE_FORTE | Active | Suppressed | Suppressed | Active | Suppressed |
| 04_BASSIN_CRITIQUE | Active | Suppressed | Suppressed | Suppressed | Active |

Do not insert the standalone backup models into the master. Open one at a time if configurations cannot be created. The conceptual CAD contains three sensors; the Demo3 firmware operates two. Water volumes are illustrative. These are neutral STEP files, not native SolidWorks constraints or configurations. Actual import remains to be verified.
