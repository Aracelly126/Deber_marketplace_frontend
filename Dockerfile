# Etapa 1: Construcción del Frontend
# Utilizamos Node.js 20 para instalar dependencias y construir el proyecto
FROM node:20-alpine AS build

# Directorio de trabajo dentro del contenedor
WORKDIR /app

# Copiamos package.json y package-lock.json primero (para aprovechar el cache)
COPY package*.json ./

# Instalamos las dependencias
RUN npm install

# Copiamos todo el código fuente
COPY . .

# Construimos el proyecto React con Vite
# Esto genera una carpeta 'dist' con los archivos estáticos optimizados
RUN npm run build

# Etapa 2: Servir el Frontend con Nginx
# Nginx es un servidor web ligero y eficiente para servir archivos estáticos
FROM nginx:alpine

# Copiamos los archivos construidos desde la etapa anterior
COPY --from=build /app/dist /usr/share/nginx/html

# Copiamos una configuración personalizada de Nginx
# Esto es necesario para que React Router funcione correctamente
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Exponemos el puerto 80 (puerto estándar HTTP)
EXPOSE 80

# Nginx se inicia automáticamente con la imagen base
CMD ["nginx", "-g", "daemon off;"]
