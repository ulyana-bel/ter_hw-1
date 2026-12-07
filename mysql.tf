variable "remote_host" {
  type        = string
  description = "SSH connection string to remote Docker host"
}

# Перенастраиваем провайдер docker на удалённый сервер
provider "docker" {
  host = var.remote_host
}

# Генерируем два разных пароля: для root и для пользователя wordpress
resource "random_password" "mysql_root_password" {
  length           = 16
  special          = false
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
}

resource "random_password" "mysql_user_password" {
  length           = 16
  special          = false
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
}

# Скачиваем образ mysql:8 на удалённую ВМ
resource "docker_image" "mysql" {
  name         = "mysql:8"
  keep_locally = true
}

# Запускаем контейнер на порту 127.0.0.1:3306 с переменными окружения
resource "docker_container" "mysql" {
  name  = "mysql_wordpress"
  image = docker_image.mysql.image_id

  ports {
    ip       = "127.0.0.1"
    internal = 3306
    external = 3306
  }

  env = [
    "MYSQL_ROOT_PASSWORD=${random_password.mysql_root_password.result}",
    "MYSQL_DATABASE=wordpress",
    "MYSQL_USER=wordpress",
    "MYSQL_PASSWORD=${random_password.mysql_user_password.result}",
    "MYSQL_ROOT_HOST=%"
  ]
}
