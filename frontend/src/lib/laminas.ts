import type { ClinicKind } from './types';

/** La lámina grabada de cada giro (static/laminas) con sus medidas reales. */
export interface LaminaRef {
  n: string;
  w: number;
  h: number;
}
const medico = { n: 'medico', w: 760, h: 1212 };

export const LAMINA_GIRO: Record<ClinicKind, LaminaRef> = {
  GENERAL_MEDICAL: medico,
  INTERNAL_MEDICINE: medico,
  DENTAL: { n: 'dental', w: 860, h: 758 },
  PEDIATRICS: { n: 'pediatria', w: 900, h: 1313 },
  PHYSIOTHERAPY: { n: 'mano-musculo', w: 640, h: 1141 },
  NUTRITION: { n: 'nutricion', w: 860, h: 948 },
  PSYCHOLOGY: { n: 'psicologia', w: 860, h: 771 },
  DERMATOLOGY: { n: 'mano-piel', w: 700, h: 1149 },
  GYNECOLOGY: { n: 'escena', w: 1000, h: 1223 },
  ORTHOPEDICS: { n: 'mano-hueso', w: 640, h: 1161 },
  VETERINARY: { n: 'veterinaria', w: 1100, h: 599 },
  CHIROPRACTIC: { n: 'rehabilitacion', w: 560, h: 1332 }
};
