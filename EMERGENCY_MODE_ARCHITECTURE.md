# LUMO SOS: Emergency Offline Communication Protocol

**Status:** Draft Architecture
**Scope:** Hyper-Local (30m - 100m radius)
**Technology:** Peer-to-Peer (BLE + Wi-Fi Direct)
**Use Case:** Disaster Recovery, Grid-Down Communication

---

## 1️⃣ Core Philosophy: "No Grid, No Problem"

This module is designed for **extreme edge cases** where cellular networks and internet infrastructure have failed. It converts the smartphone into a high-tech "Walkie-Talkie".

**Strict Boundaries (Realistic Expectations):**
*   **Range:** NOT global. NOT satellite. Only works with people physically nearby (approx. 100 meters).
*   **Discovery:** Uses Bluetooth Low Energy (BLE) to find peers.
*   **Data:** Uses Wi-Fi Direct (Android) or Multipeer Connectivity (iOS) for heavy lifting (Voice/Text).

---

## 2️⃣ Architecture: The "P2P Web"

We implement a **Mesh-Like Star Topology** focused on rapid connection.

### A. Discovery Layer (The Handshake)
*   **Tech:** `nearby_connections` (Google Nearby API / iOS Multipeer).
*   **Strategy:** `P2P_CLUSTER` (allows M-to-N connections).
*   **Role:**
    1.  Advertise presence: "ID: User123 | Status: SAFE"
    2.  Scan for neighbors.
    3.  Auto-connect to strongest signal.

### B. Transport Layer (The Pipe)
*   **Payloads:**
    *   `BYTES`: Short text messages, coordinates, health status.
    *   `STREAM`: Real-time audio (Voice Call).
*   **Reliability:** Auto-reconnect mechanism if signal drops.

### C. Voice Layer (WebRTC over P2P)
*   Standard WebRTC requires a signaling server (usually Cloud).
*   **Our Innovation:** We use the **Nearby Connection itself** as the signaling server.
    *   SDP Offer/Answer exchanged via `BYTES` payload.
    *   ICE Candidates exchanged via `BYTES` payload.
    *   Audio stream flows directly peer-to-peer.

---

## 3️⃣ User Experience: Panic-Safe UI

The Emergency UI is distinct from the main app. It is high-contrast, large-buttoned, and assumes high user stress.

1.  **Radar View:**
    *   Central pulse showing "Scanning...".
    *   Nearby users appear as dots with distance estimates.
2.  **SOS Broadcast:**
    *   One-tap "I AM SAFE" or "I NEED HELP" status update.
    *   Broadcasts to all connected peers instantly.
3.  **Walkie-Talkie:**
    *   Push-to-Talk interface (simpler than full duplex call during chaos).
    *   Or "Call" button for full WebRTC session.

---

## 4️⃣ Store Safety & Compliance

To ensure approval on Play Store / App Store:

*   **Permissions:** App MUST request Location (Android 12+ Fine Location) and Bluetooth/WiFi explicitly "for connecting to nearby devices".
*   **Disclaimer:** "This feature works effectively within 50-100 meters. Obstacles may reduce range. Do not rely solely on this for life-critical rescue."
*   **No False Claims:** We explicit state "Local Communication Only".

---

## 5️⃣ Implementation Roadmap

1.  **Dependency:** `nearby_connections: ^4.0.0`
2.  **Service:** `NearbyBeaconService.dart` (Handles advertising/discovery).
3.  **Signaling:** `P2PSignalingClient.dart` (WebRTC glue).
4.  **UI:** `EmergencyRadarScreen.dart`.

---

## 6️⃣ Sequence Diagram (Voice Call)

```mermaid
sequenceDiagram
    participant A as User A (Caller)
    participant B as User B (Receiver)
    participant N as Nearby Transport

    A->>N: Connect(User B)
    N-->>B: ConnectionRequest
    B->>N: AcceptConnection
    N-->>A: Connected!
    
    A->>A: Create WebRTC Offer
    A->>N: Send(Offer JSON)
    N->>B: Receive(Offer JSON)
    
    B->>B: SetRemoteDesc(Offer)
    B->>B: Create Answer
    B->>N: Send(Answer JSON)
    N->>A: Receive(Answer JSON)
    
    A->>A: SetRemoteDesc(Answer)
    
    A->>B: [P2P AUDIO STREAM ESTABLISHED]
```
