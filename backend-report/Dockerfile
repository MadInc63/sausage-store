FROM python:latest
ADD app /app
WORKDIR /app
RUN pip install -r requirements.txt
RUN apt-get update && apt-get install -y wget ca-certificates
RUN wget -O /usr/local/share/ca-certificates/YandexInternalRootCA.crt https://storage.yandexcloud.net/cloud-certs/CA.pem
RUN update-ca-certificates
ENTRYPOINT ["python"]
CMD ["app.py"]
EXPOSE 8080
