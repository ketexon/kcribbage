package server

import (
	"bytes"
	"encoding/binary"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"sync"
)

type Connection struct {
	Conn      net.Conn
	Lobby     *Lobby
	Mu        sync.Mutex
	MessageCh chan any
}

func NewConnection(conn net.Conn) *Connection {
	return &Connection{
		Conn:      conn,
		Lobby:     nil,
		Mu:        sync.Mutex{},
		MessageCh: make(chan any, 10),
	}
}

func (c *Connection) ProcessMessages() {
	for msg := range c.MessageCh {
		// Convert to JSON
		data, err := json.Marshal(msg)
		if err != nil {
			fmt.Println("Error marshalling JSON:", err)
			continue
		}

		// Length prefix
		lengthBuf := new(bytes.Buffer)
		binary.Write(lengthBuf, binary.BigEndian, uint16(len(data)))

		_, err = c.Conn.Write(lengthBuf.Bytes())
		if err != nil {
			fmt.Println("Error writing length prefix:", err)
			return
		}
		_, err = c.Conn.Write(data)
		if err != nil {
			fmt.Println("Error writing message:", err)
			return
		}
	}
}

func (c *Connection) Close() {
	c.Mu.Lock()
	defer c.Mu.Unlock()

	c.Conn.Close()
	close(c.MessageCh)

	c.Conn = nil
	c.Lobby = nil
	c.MessageCh = nil
}

func (c *Connection) SendNewMsg(ty ServerMsgType, data any) {
	c.SendMsg(NewServerMessage(ty, data))
}

func (c *Connection) SendMsg(msg ServerMsg) {
	c.MessageCh <- msg
}

func (c *Connection) SendError(code ServerErrCode, msg string) {
	c.MessageCh <- NewServerMessage(serverMsgTypeError, ServerMessageError{Code: code, Message: msg})
}

func (c *Connection) ReadMessage() (ClientMsg, error) {
	// read the length prefix
	lengthBuf := make([]byte, 2)
	_, err := io.ReadFull(c.Conn, lengthBuf)
	if err != nil {
		return ClientMsg{}, err
	}

	length := binary.BigEndian.Uint16(lengthBuf)

	// read the message
	messageBuf := make([]byte, length)
	_, err = io.ReadFull(c.Conn, messageBuf)
	if err != nil {
		return ClientMsg{}, err
	}

	var msg ClientMsg
	err = json.Unmarshal(messageBuf, &msg)
	if err != nil {
		return ClientMsg{}, err
	}

	return msg, nil
}
