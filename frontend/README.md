# JolCargo: пульт диспетчера

React 19, TypeScript, Vite, Tailwind. О проекте: [корневой README](../README.md).

```bash
npm install && npm run dev
```

| Переменная | По умолчанию |
|---|---|
| `VITE_API_URL` | `http://localhost:8080/api/v1` |
| `VITE_WS_URL` | `ws://localhost:8080/ws` |

Если сервер не отвечает при загрузке, пульт открывается в режиме «Демо». Ошибки брони в живом режиме показываются как есть и примерами не подменяются.

- `src/components/dashboard/JolMatchPanel.tsx` — подбор рейса
- `src/services/apiClient.ts`, `wsClient.ts` — REST и WebSocket
- `src/services/demoMatch.ts` — упрощённый подбор для демо
