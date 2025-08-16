package server

import (
	"fmt"
	"io"
	"net"
	"sync"
)

type Server struct {
	connections map[net.Conn]*Connection
	lobbies     map[string]*Lobby
	mu          sync.RWMutex
	handlers    map[ClientMessageType]func(*Server, *Connection, ClientMsg)
}

func NewServer() *Server {
	return &Server{
		connections: make(map[net.Conn]*Connection),
		lobbies:     make(map[string]*Lobby),
		mu:          sync.RWMutex{},
		handlers: map[ClientMessageType]func(*Server, *Connection, ClientMsg){
			clientMsgTypeCreateLobby: (*Server).createLobby,
			clientMsgTypeJoinLobby:   (*Server).joinLobby,
			clientMsgTypeStartMatch:  (*Server).startMatch,
			clientMsgTypeSelectCard:  (*Server).handleMatchMessage,
			clientMsgTypeAddToCrib:   (*Server).handleMatchMessage,
		},
	}
}

func (s *Server) Run(port string) {
	listener, err := net.Listen("tcp", port)
	if err != nil {
		panic(err)
	}
	defer listener.Close()

	fmt.Println("Server is listening on port", port, "...")

	for {
		conn, err := listener.Accept()
		if err != nil {
			fmt.Println("Error accepting connection:", err)
			continue
		}
		fmt.Println("New connection from", conn.RemoteAddr(), "to", conn.LocalAddr())

		go s.HandleConnection(conn)
	}
}

func (s *Server) HandleConnection(conn net.Conn) {
	s.mu.Lock()
	connection := NewConnection(conn)
	s.connections[conn] = connection
	s.mu.Unlock()

	go connection.ProcessMessages()

	defer connection.Close()

	for {
		msg, err := connection.ReadMessage()
		if err != nil {
			if err != io.EOF {
				fmt.Println("Error reading message:", err)
			}
			break
		}

		s.handleMessage(connection, msg)
	}

	// free the connection
	s.removeFromLobby(connection)

	s.mu.Lock()
	delete(s.connections, conn)
	s.mu.Unlock()

	fmt.Println("Connection closed:", conn.RemoteAddr())
}

func (s *Server) handleMessage(connection *Connection, msg ClientMsg) {
	if handler, exists := s.handlers[msg.Type]; exists {
		handler(s, connection, msg)
		return
	}
	fmt.Println("Unknown message type:", msg.Type)
	connection.SendError(1, "Unknown message type")
}
