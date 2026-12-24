package ws

import (
	"log/slog"
	"sync"
)

type Hub struct {
	// Registered clients mapped by trip_id ("" or "all" for global subscribers)
	rooms      map[string]map[*Client]bool
	register   chan *Subscription
	unregister chan *Subscription
	broadcast  chan *EventMessage
	mu         sync.RWMutex
}

type Subscription struct {
	Client *Client
	TripID string
}

func NewHub() *Hub {
	return &Hub{
		rooms:      make(map[string]map[*Client]bool),
		register:   make(chan *Subscription),
		unregister: make(chan *Subscription),
		broadcast:  make(chan *EventMessage, 256),
	}
}

func (h *Hub) Run() {
	for {
		select {
		case sub := <-h.register:
			h.mu.Lock()
			clients := h.rooms[sub.TripID]
			if clients == nil {
				clients = make(map[*Client]bool)
				h.rooms[sub.TripID] = clients
			}
			clients[sub.Client] = true
			h.mu.Unlock()
			slog.Debug("ws client registered to room", "trip_id", sub.TripID)

		case sub := <-h.unregister:
			h.mu.Lock()
			if clients, ok := h.rooms[sub.TripID]; ok {
				if _, ok := clients[sub.Client]; ok {
					delete(clients, sub.Client)
					close(sub.Client.Send)
					if len(clients) == 0 {
						delete(h.rooms, sub.TripID)
					}
				}
			}
			h.mu.Unlock()
			slog.Debug("ws client unregistered from room", "trip_id", sub.TripID)

		case msg := <-h.broadcast:
			h.mu.Lock() // медленные клиенты удаляются из комнаты прямо здесь
			// Send to specific trip room
			if clients, ok := h.rooms[msg.TripID]; ok {
				for client := range clients {
					select {
					case client.Send <- msg:
					default:
						close(client.Send)
						delete(clients, client)
					}
				}
			}
			// Also send to global "all" listeners
			if globalClients, ok := h.rooms["all"]; ok && msg.TripID != "all" {
				for client := range globalClients {
					select {
					case client.Send <- msg:
					default:
						close(client.Send)
						delete(globalClients, client)
					}
				}
			}
			h.mu.Unlock()
		}
	}
}

func (h *Hub) Broadcast(msg *EventMessage) {
	h.broadcast <- msg
}
