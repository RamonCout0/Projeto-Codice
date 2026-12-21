package cidade

import (
	"crypto/ed25519"
	"navicity/internal/sim"
	"os"
	"reflect"
	"testing"
)

func TestReabrir(t *testing.T) {
	dir := t.TempDir()
	s := sim.Nova(sim.MapaInicial(), 42)
	elenco := sim.ElencoDeTeste()
	if err := s.Povoar(elenco); err != nil {
		t.Fatal(err)
	}
	c := Nova(s, 1)
	if err := c.Preparar(dir); err != nil {
		t.Fatal(err)
	}
	id := elenco[0].ID
	k := make(ed25519.PublicKey, 32)
	k[2] = 255
	c.chaves[id] = k
	for _, f := range s.Avancar(12000) {
		c.guardar(f)
	}
	if err := c.Salvar(); err != nil {
		t.Fatal(err)
	}
	outro := Nova(sim.Nova(sim.MapaInicial(), 1), 1)
	if err := outro.Preparar(dir); err != nil {
		t.Fatal(err)
	}
	if outro.porChave[string(k)] != id || !reflect.DeepEqual(c.fatos, outro.fatos) || len(outro.fatos) == 0 {
		t.Fatal("histórico ou identidade alterados")
	}
	if !reflect.DeepEqual(s.Avancar(30000), outro.sim.Avancar(30000)) {
		t.Fatal("a simulação divergiu após reinício")
	}
	if err := os.WriteFile(c.arquivo, []byte("incompleto"), 0600); err != nil {
		t.Fatal(err)
	}
	if err := Nova(s, 1).Preparar(dir); err == nil {
		t.Fatal("aceitou arquivo corrompido")
	}
}
