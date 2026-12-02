# D11 five-bit character encoding
alphabet = "@abcdefghijklmnopqrstuvwxyz[/]._"

ciphertext = "oiytmmvk"

print("Key | Binary | Decrypted text")
print("-" * 35)

for key in range(32):
    plaintext = ""

    for char in ciphertext:
        encrypted_value = alphabet.index(char)
        decrypted_value = encrypted_value ^ key
        plaintext += alphabet[decrypted_value]

    print(f"{key:2d}  | {key:05b}  | {plaintext}")