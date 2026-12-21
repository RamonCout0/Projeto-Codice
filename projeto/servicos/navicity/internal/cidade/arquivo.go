package cidade

import (
	"bytes"
	"crypto/ed25519"
	"encoding/json"
	"fmt"
	"hash/crc32"
	"navicity/internal/sim"
	"os"
	"path/filepath"
)

type arquivo struct {
	Versao    int
	Motor     sim.Retrato
	Historico []sim.Fato
	Chaves    map[sim.NaviID]ed25519.PublicKey
}
type pacote struct {
	Dados json.RawMessage
	CRC   uint32
}

// Preparar deve ser chamado antes de Rodar. Um arquivo inválido não é substituído.
func (c *Cidade) Preparar(dir string) error {
	if dir == "" {
		return nil
	}
	if err := os.MkdirAll(dir, 0700); err != nil {
		return err
	}
	nome := filepath.Join(dir, "cidade.json")
	b, err := os.ReadFile(nome)
	if os.IsNotExist(err) {
		c.arquivo = nome
		return c.Salvar()
	}
	if err != nil {
		return err
	}
	var p pacote
	if json.Unmarshal(b, &p) != nil || p.CRC != crc32.ChecksumIEEE(p.Dados) {
		return fmt.Errorf("arquivo de cidade incompleto ou corrompido")
	}
	var a arquivo
	if json.Unmarshal(p.Dados, &a) != nil || a.Versao != 1 {
		return fmt.Errorf("versão da cidade incompatível")
	}
	motor, err := sim.Restaurar(a.Motor, c.sim.Mapa())
	if err != nil {
		return err
	}
	indice := make(map[string]sim.NaviID)
	for id, k := range a.Chaves {
		n, ok := motor.Navi(id)
		if !ok || n.GM || len(k) != ed25519.PublicKeySize {
			return fmt.Errorf("identidade inválida")
		}
		if _, ok := indice[string(k)]; ok {
			return fmt.Errorf("identidade duplicada")
		}
		indice[string(k)] = id
	}
	if a.Chaves == nil {
		return fmt.Errorf("faltam as identidades")
	}
	c.sim, c.fatos, c.chaves, c.porChave, c.arquivo = motor, a.Historico, a.Chaves, indice, nome
	return nil
}
func (c *Cidade) Motor() *sim.Sim { return c.sim }

// Salvar roda no laço da cidade ou depois de seu encerramento.
func (c *Cidade) Salvar() error {
	if c.arquivo == "" {
		return nil
	}
	e, err := c.sim.EstadoAtual()
	if err != nil {
		return err
	}
	dados, err := json.Marshal(arquivo{1, e, c.fatos, c.chaves})
	if err != nil {
		return err
	}
	var b bytes.Buffer
	if err = json.NewEncoder(&b).Encode(pacote{dados, crc32.ChecksumIEEE(dados)}); err != nil {
		return err
	}
	f, err := os.CreateTemp(filepath.Dir(c.arquivo), ".cidade-*")
	if err != nil {
		return err
	}
	defer os.Remove(f.Name())
	_, err = f.Write(b.Bytes())
	if err == nil {
		err = f.Sync()
	}
	if fechar := f.Close(); err == nil {
		err = fechar
	}
	if err != nil {
		return err
	}
	return os.Rename(f.Name(), c.arquivo)
}
