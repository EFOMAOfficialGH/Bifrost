# Bifrost protocol

## Version 1

Every endpoint starts with `/bifrost/v1`. JSON uses UTF-8 and field names shown here are part of the protocol. Unknown JSON fields must be ignored so newer clients can talk to older clients.

## Device information

`GET /bifrost/v1/device` returns:

```json
{"protocolVersion":1,"deviceId":"device-123","name":"Bifrost Phone","deviceType":"android","port":43821,"capabilities":["chunked-resume-v2","text-share-v1"]}
```

The device ID is not a password. Later milestones will add certificate fingerprints and pairing.

## Text sharing

Both devices must be reachable on the same local network. The sender posts a UTF-8 JSON object to `POST /bifrost/v1/text`, with the sender identity in the same headers used by file transfers:

```text
X-Bifrost-Device-Id: device-123
X-Bifrost-Device-Name: Bifrost Phone
Content-Type: application/json
```

```json
{"text":"A message to share"}
```

The text itself may be up to 64 KiB when encoded as UTF-8. An accepted message returns HTTP `202` with `{"received":true}`; the receiver displays a **Text Received** dialog where the recipient can edit the text and copy it to the clipboard. Empty messages are rejected. Devices that support this endpoint advertise the `text-share-v1` capability in their device information.

Text uses the app's existing local HTTP transport. It is not end-to-end encrypted; do not send sensitive text over an untrusted network.

## Offer and acceptance

The sender sends a JSON offer to `POST /bifrost/v1/offers`:

```json
{"transferId":"t-123","files":[{"fileId":"f-1","name":"photo.jpg","size":1200,"sha256":"..."}],"totalBytes":1200}
```

A receiver that accepts responds with HTTP `202` and:

```json
{"transferId":"t-123","accepted":true}
```

A receiver that declines responds with HTTP `409` and `accepted:false`.

## Streaming one file

After acceptance, the sender streams bytes with:

```text
PUT /bifrost/v1/transfers/{transferId}/files/{fileId}
Content-Length: <file size>
X-Bifrost-Filename: <display name>
X-Bifrost-SHA256: <lowercase hexadecimal SHA-256>
```

The request body is streamed directly from disk. Neither side loads the whole file into memory. The receiver writes to a temporary file, calculates SHA-256 while writing, and only renames it to the final name after the checksum matches.

A successful file response is HTTP `201` with `{"received":true,"sha256":"..."}`. A mismatch is HTTP `422`; the temporary file is deleted.

## Error codes

`400` means malformed input, `404` means an unknown route or transfer, `409` means declined or conflicting transfer, `413` means a configured size limit was exceeded, and `422` means invalid message content or checksum failure. The body contains a short JSON `error` string safe to show to a user.

## Transport and security boundary

The server can bind HTTPS when supplied a Dart `SecurityContext`, but the app's current runtime uses plain HTTP on the local network for file and text transfers. This does not provide end-to-end encryption or authenticated transport. Do not send sensitive text over an untrusted network; certificate provisioning and trusted-device transport security remain future work.
