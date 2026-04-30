from email.message import EmailMessage

# Criar a mensagem
msg = EmailMessage()
msg['Subject'] = 'Teste de Mensagem'
msg['From'] = 'remetente@exemplo.com'
msg['To'] = 'destinatario@exemplo.com'
msg.set_content('Olá,\n\nEsta é uma mensagem gerada automaticamente.\n\nAtenciosamente,\nEquipe')

# Salvar como arquivo .eml
with open('mensagem.eml', 'wb') as f:
    f.write(bytes(msg))

print("Arquivo mensagem.eml gerado com sucesso!")
