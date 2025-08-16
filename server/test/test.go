package main

import (
	"encoding/json"
	"fmt"
)

type ServerMessage struct {
	Type string `json:"type"`
	Data any    `json:"data,omitempty"`
}

func main() {
	serverMsg := ServerMessage{
		Type: "meow",
		Data: nil,
	}

	out, err := json.Marshal(serverMsg)

	if err != nil {
		fmt.Println("Error: ", err)
		return
	}

	fmt.Println(string(out))

	// input := []byte(`{ "hi": "value" }`)
	// var value json.RawMessage
	// err := json.Unmarshal(input, &value)

	// if err != nil {
	// 	fmt.Println("Error: ", err)
	// 	return
	// }

	// var m map[string]string
	// json.Unmarshal(value, &m)
	// fmt.Println(m)
}
