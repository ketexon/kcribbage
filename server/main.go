package main

import "ketexon.xyz/cribbage_server/v2/server"

const port = ":59924"

func main() {
	server := server.NewServer()
	server.Run(port)
}
