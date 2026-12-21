package sim

import (
	"container/heap"
	"fmt"
)

// Retrato contém somente valores do motor, sem conexões ou temporizadores do SO.
// O chamador serializa antes de liberar a goroutine dona da simulação.
type Retrato struct {
	Agora         Instante
	Presentes     [][]NaviID
	Navis         []registro
	Fila          []agendamento
	Seq, SeqFatos uint64
	Pendentes     []Fato
	Gerador       []byte
}
type registro struct {
	Dados    Navi
	NecEm    Instante
	Visitas  []Instante
	Relacoes map[NaviID]*Relacao
	Recusas  map[NaviID]Instante
	Geracao  uint64
}
type agendamento struct {
	Quando      Instante
	Seq         uint64
	Tipo        tipoEvento
	Navi, Outro NaviID
	Geracao     uint64
}

func (s *Sim) EstadoAtual() (Retrato, error) {
	b, err := s.fonte.MarshalBinary()
	if err != nil {
		return Retrato{}, err
	}
	e := Retrato{Agora: s.agora, Presentes: s.presentes, Seq: s.seq, SeqFatos: s.seqFatos, Pendentes: s.fatos, Gerador: b}
	for _, n := range s.navis {
		e.Navis = append(e.Navis, registro{*n, n.necEm, n.visitas, n.relacoes, n.recusas, n.gen})
	}
	for _, a := range s.fila {
		e.Fila = append(e.Fila, agendamento{a.quando, a.seq, a.tipo, a.navi, a.outro, a.gen})
	}
	return e, nil
}
func Restaurar(e Retrato, m *Mapa) (*Sim, error) {
	s := Nova(m, 0)
	if len(e.Presentes) != m.NumAreas() || e.Agora < 0 {
		return nil, fmt.Errorf("mapa ou relógio incompatível")
	}
	if err := s.fonte.UnmarshalBinary(e.Gerador); err != nil {
		return nil, err
	}
	s.agora, s.presentes, s.seq, s.seqFatos, s.fatos = e.Agora, e.Presentes, e.Seq, e.SeqFatos, e.Pendentes
	for _, r := range e.Navis {
		n := r.Dados
		if n.Perfil.Validar() != nil || s.porID[n.ID] != nil || len(r.Visitas) != m.NumAreas() || int(n.Area) >= m.NumAreas() || int(n.Destino) >= m.NumAreas() || n.Estado > Conversando {
			return nil, fmt.Errorf("NAVI inválida no arquivo")
		}
		n.necEm, n.visitas, n.relacoes, n.recusas, n.gen = r.NecEm, r.Visitas, r.Relacoes, r.Recusas, r.Geracao
		if n.relacoes == nil {
			n.relacoes = make(map[NaviID]*Relacao)
		}
		if n.recusas == nil {
			n.recusas = make(map[NaviID]Instante)
		}
		s.navis = append(s.navis, &n)
		s.porID[n.ID] = &n
	}
	for area, ids := range e.Presentes {
		for _, id := range ids {
			if n := s.porID[id]; n == nil || int(n.Area) != area {
				return nil, fmt.Errorf("presença inconsistente")
			}
		}
	}
	for _, a := range e.Fila {
		if s.porID[a.Navi] == nil || a.Tipo > evFimConversa || a.Quando < e.Agora {
			return nil, fmt.Errorf("evento inválido")
		}
		s.fila = append(s.fila, evento{a.Quando, a.Seq, a.Tipo, a.Navi, a.Outro, a.Geracao})
	}
	heap.Init(&s.fila)
	return s, nil
}
