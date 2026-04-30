
# -*- coding: utf-8 -*-

import pandas as pd
import requests
from string import Template
from datetime import datetime
import xml.etree.ElementTree as ET

# Fun��o para obter o token OAuth
def obter_token():
    url_token = "http://localhost:8080/service/oauth/token"
    payload = {
        'client_id': 'client',
        'client_secret': 'secret',
        'grant_type': 'password',
        'username': 'AA',
        'password': 'AA'
    }

    response = requests.post(url_token, params=payload)
    if response.status_code == 200:
        token_data = response.json()
        return token_data.get('access_token')
    else:
        raise Exception(f"Erro ao obter token: {response.status_code} - {response.text}")
    

def extrair_sequencial_log(xml_resposta):
    root = ET.fromstring(xml_resposta)
    numero_sequencial_log = root.find('.//return').text
    return numero_sequencial_log

def montar_xml_proximo_sequencial_log(codigo):
    xml_template = Template('''<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:proc="processamento.credito.com">
   <soapenv:Header/>
   <soapenv:Body>
      <proc:proximoSequencial>
         <codigo>$codigo</codigo>
      </proc:proximoSequencial>
   </soapenv:Body>
</soapenv:Envelope>''')

    return xml_template.substitute(codigo=codigo)


def enviar_soap(xml_envelope, token, url_service):
  
    headers = {
        'Content-Type': 'text/xml',
        'Authorization': f'Bearer {token}'
    }
    
    response = requests.post(url_service, data=xml_envelope, headers=headers)
    if response.status_code == 200:
        print("requisicao enviada com sucesso!")
        print("Resposta:", response.text)
        return response.text
    else:
        raise Exception(f"Erro ao enviar requisicao: {response.status_code} - {response.text}")


def obter_numeros_lote(caminho_arquivo_excel):
    print("numeros de lotes")
    df = pd.read_excel(caminho_arquivo_excel, usecols=['numero_lote'])
    
    # Pega todos os valores da coluna 'numero_lote' e retorna como uma lista
    numeros_lote = df['numero_lote'].tolist()
    print(df)

    # Supondo que o n�mero de lote esteja em uma coluna chamada 'numero_lote'
    # Ajuste conforme o formato do seu arquivo    
    return numeros_lote

def montar_xml_efetivar_lote(codigo_empresa, codigo_unidade, numero_lote, numero_sequencial_log):
    xml_template = Template('''<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
    <soap:Body>
        <ns2:efetivarLote xmlns:ns2="processamento.credito.com">
            <lote>
                <codigoEmpresa>$codigoEmpresa</codigoEmpresa>
                <codigoUnidade>$codigoUnidade</codigoUnidade>
                <numeroSequencialLog>$numeroSequencialLog</numeroSequencialLog>
                <numeroLote>$numeroLote</numeroLote>
            </lote>
        </ns2:efetivarLote>
    </soap:Body>
</soap:Envelope>''')

    numero_lote_final = int(numero_lote) + 1

    # Substituindo os valores no template
    xml_final = xml_template.substitute(
        codigoEmpresa=codigo_empresa,
        codigoUnidade=codigo_unidade,
        numeroLote=numero_lote,
        numeroLoteFinal=numero_lote_final,
        numeroSequencialLog=numero_sequencial_log
    )

    return xml_final

def executar_para_lotes(codigo_empresa, codigo_unidade, caminho_arquivo_excel):
    try:
        token = token_gerado;

        numeros_lote = obter_numeros_lote(caminho_arquivo_excel)
        
        for numero_lote in numeros_lote:
            print(f"Processando Numero de Lote: {numero_lote}")

            # Passo 4: Montar e enviar o XML para gerar o pr�ximo sequencial de log
            xml_proximo_sequencial_log = montar_xml_proximo_sequencial_log(codigo_empresa)
            resposta_sequencial_log = enviar_soap(xml_proximo_sequencial_log, token, "http://localhost:8080/service/ProcessamentoService/Processamento")

            # Passo 5: Extrair numeroSequencialLog da resposta
            numero_sequencial_log = extrair_sequencial_log(resposta_sequencial_log)
            print(numero_sequencial_log);
            
            # Passo 6: Montar e enviar o pr�ximo XML de efetiva��o de lote com o n�mero de sequencial
            xml_efetivar_lote = montar_xml_efetivar_lote(codigo_empresa, codigo_unidade, numero_lote, numero_sequencial_log)
            enviar_soap(xml_efetivar_lote, token, "http://localhost:8080/service/ProcessamentoService/Processamento")

    except Exception as e:
        print(f"Erro: {e}")

# Definir os par�metros de empresa e unidade e executar
codigo_empresa = '5'  # Par�metro de c�digo da empresa
codigo_unidade = '1'  # Par�metro de c�digo da unidade
token_gerado = ""
# Executar a fun��o para todos os n�meros de lote
executar_para_lotes(codigo_empresa, codigo_unidade, caminho_arquivo_excel)
