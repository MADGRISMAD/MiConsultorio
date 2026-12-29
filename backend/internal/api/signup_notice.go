package api

import (
	netmail "net/mail"
	"strings"

	"github.com/madgrismad/miconsultorio/backend/internal/mail"
)

// signupNotice tells the platform team that someone created an account, with the plan they asked to try (the "Solicitar demo"
// card they pressed) so it can be activated for them: every trial starts on Básico. It goes to DEMO_TO (or the address the
// platform mail is sent from) with copy to DEMO_CC, and answering it writes to the person.
func (s *Server) signupNotice(req registerRequest, requestedPlan, clinicID string) {
	to, cc := s.teamRecipients()
	if to == "" {
		return
	}
	asked := "Ninguno (Probar gratis)"
	if pl, ok := planByID(requestedPlan); ok {
		asked = pl.Name
	}
	link := s.appLink("/plataforma/negocios/" + clinicID)
	lines := [][2]string{
		{"Plan solicitado", asked}, {"Plan activado", "Básico (prueba de " + itoa(TrialDays) + " días)"},
		{"Nombre", req.Name}, {"Consultorio", req.ClinicName}, {"Correo", req.Email}, {"Teléfono", req.Phone}, {"Usuario", req.Username},
	}
	text := "Nuevo registro desde el sitio.\n\n"
	for _, l := range lines {
		if l[1] != "" {
			text += l[0] + ": " + l[1] + "\n"
		}
	}
	text += "\nSi pidió otro plan, actívalo desde Plataforma > Negocios > Licencia:\n" + link + "\n"
	body := layoutNote("Nuevo registro desde el sitio", mailRows(lines)+
		"<p style=\"margin:0\">Si pidió otro plan, actívalo en su ficha, en Licencia. Si respondes este correo, le escribes a la persona.</p>"+button(link, "Ver el negocio"), teamNote)
	subject := "Nuevo registro · plan solicitado: " + asked
	if req.ClinicName != "" {
		subject += " · " + strings.TrimSpace(req.ClinicName)
	}
	m := mail.Message{To: []string{to}, Cc: cc, Subject: subject, Text: text, HTML: body}
	if addr, err := netmail.ParseAddress(req.Email); err == nil {
		m.ReplyTo = addr.String()
	}
	s.sendMail(m)
}
