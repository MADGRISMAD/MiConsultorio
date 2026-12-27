export type ApptStatus = 'pending_payment' | 'scheduled' | 'confirmed' | 'arrived' | 'in_progress' | 'completed' | 'no_show' | 'cancelled';

export interface Appt {
  id: string;
  /** anticipo pagado en línea y su estado (none, pending, paid, refunded, kept, applied) */
  deposit_cents?: number;
  deposit_state?: 'none' | 'pending' | 'paid' | 'refunded' | 'kept' | 'applied';
  /** package of the patient that pays this visit with one of its sessions */
  package_id?: string | null;
  patient_id: string | null;
  names: string;
  last_names: string;
  CURP: string;
  date: string;
  startHour: string;
  endHour: string;
  details: string;
  professional_id: string | null;
  professional_name: string;
  status: ApptStatus;
  room: string;
  source: 'staff' | 'online' | 'portal';
  service_id: string | null;
  service_name: string;
  phone: string;
  email: string;
  encounter_id: string | null;
  sale_id: string | null;
  cancel_reason: string;
  arrived_at: string | null;
  started_at: string | null;
  finished_at: string | null;
  reminders_consent: boolean;
  /** presencial, videollamada (con su enlace) o null: como era antes de elegirlo por cita */
  modality: 'presencial' | 'videollamada' | null;
  video_url: string;
  /** the appointment's date and time (clinic zone) as an instant, and when it can start being worked (one hour before) */
  starts_at: string | null;
  opens_at: string | null;
  /** present only on the answer that closed the appointment: the consultation was queued at the register */
  charge?: { id: string; total_cents: number };
}

export interface ApptInput {
  patient_id: string | null;
  names: string;
  last_names: string;
  CURP: string;
  date: string;
  startHour: string;
  endHour: string;
  details: string;
  professional_id: string | null;
  service_id: string | null;
  room: string;
  phone: string;
  email: string;
  reminders_consent: boolean;
  overbook: boolean;
  /** '' deja la cita como está */
  modality: '' | 'presencial' | 'videollamada';
}

export function emptyApptInput(): ApptInput {
  return {
    patient_id: null, names: '', last_names: '', CURP: '', date: '', startHour: '', endHour: '', details: '',
    professional_id: null, service_id: null, room: '', phone: '', email: '', reminders_consent: true, overbook: false, modality: ''
  };
}

export function inputFromAppt(a: Appt): ApptInput {
  return {
    patient_id: a.patient_id, names: a.names, last_names: a.last_names, CURP: a.CURP, date: a.date, startHour: a.startHour, endHour: a.endHour,
    details: a.details, professional_id: a.professional_id, service_id: a.service_id, room: a.room, phone: a.phone, email: a.email, reminders_consent: a.reminders_consent, overbook: false, modality: a.modality ?? ''
  };
}

export type DayKey = 'mon' | 'tue' | 'wed' | 'thu' | 'fri' | 'sat' | 'sun';
export type HoursMap = Partial<Record<DayKey, [string, string][]>>;

export interface Professional {
  id: string;
  name: string;
  role: string;
  specialty: string;
  bookable: boolean;
  /** sees patients; false for an owner who only runs the clinic */
  consults: boolean;
  video_url?: string;
  slot_minutes: number;
  hours: HoursMap;
  color: string;
  /** giros this person works in; empty means all of the clinic's */
  areas?: string[];
}

export interface ProfessionalInput {
  bookable: boolean;
  consults?: boolean;
  video_url?: string;
  slot_minutes: number;
  hours: HoursMap;
  color: string;
}

export interface TimeBlock {
  id: string;
  professional_id: string | null;
  date_from: string;
  date_to: string;
  startHour: string | null;
  endHour: string | null;
  reason: string;
  created_by_name: string;
}

export interface TimeBlockInput {
  professional_id: string | null;
  date_from: string;
  date_to: string;
  startHour: string;
  endHour: string;
  reason: string;
}

export interface AgendaSettings {
  slot_minutes: number;
  rooms: string[];
  booking_enabled: boolean;
  booking_slug: string;
  booking_lead_hours: number;
  booking_horizon_days: number;
  booking_message: string;
  booking_requires_confirmation: boolean;
  booking_show_prices: boolean;
  cancel_min_hours: number;
  /** anticipo al reservar en línea, % del precio (0: no se cobra) */
  deposit_percent: number;
  remind_email: boolean;
  remind_whatsapp: boolean;
  remind_hours: number[];
  reminder_template: string;
}

export interface ServiceOption {
  id: string;
  name: string;
  duration_minutes?: number | null;
  modality?: 'presencial' | 'videollamada' | 'ambas';
  price_cents?: number;
  /** anticipo propio del servicio; null usa el de la agenda */
  deposit_percent?: number | null;
}

export interface ApptFilters {
  from?: string;
  to?: string;
  professional?: string;
  status?: string;
  room?: string;
  patient?: string;
}

/** Label and colour classes (Tailwind, theme tokens) of each status. */
export const STATUS_META: Record<ApptStatus, { label: string; tone: 'info' | 'ok' | 'warn' | 'bad' | 'muted'; card: string }> = {
  pending_payment: { label: 'Pendiente de pago', tone: 'warn', card: 'bg-app-panel text-app-ink border-app-warning border-dashed' },
  scheduled: { label: 'Por confirmar', tone: 'info', card: 'bg-app-panel text-app-ink border-app-primary/60' },
  confirmed: { label: 'Confirmada', tone: 'ok', card: 'bg-[color-mix(in_srgb,rgb(var(--app-success))_13%,rgb(var(--app-panel)))] text-app-ink border-app-success/50' },
  arrived: { label: 'Llegó', tone: 'warn', card: 'bg-[color-mix(in_srgb,rgb(var(--app-warning))_18%,rgb(var(--app-panel)))] text-app-ink border-app-warning' },
  in_progress: { label: 'En consulta', tone: 'info', card: 'tinta bg-app-panel border-app-primary/60' },
  completed: { label: 'Completada', tone: 'muted', card: 'bg-[color-mix(in_srgb,rgb(var(--app-ink))_7%,rgb(var(--app-panel)))] text-app-muted border-app-ink/14' },
  no_show: { label: 'No asistió', tone: 'bad', card: 'bg-[color-mix(in_srgb,rgb(var(--app-danger))_8%,rgb(var(--app-panel)))] text-app-muted border-app-danger/50' },
  cancelled: { label: 'Cancelada', tone: 'bad', card: 'bg-app-panel text-app-muted border-app-danger/40 line-through decoration-app-danger/50' }
};

/** Appointments that still hold their slot. */
export const isActive = (a: Appt) => a.status !== 'cancelled' && a.status !== 'no_show';

/** Tintas de imprenta: se distinguen entre sí y ninguna brilla más que la agenda. */
export const PRO_COLORS = ['#2f74b8', '#b5533c', '#4a8a5b', '#8160a8', '#a9762a', '#4c8494', '#b04f78', '#75822f'];
