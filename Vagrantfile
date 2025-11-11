# Vagrantfile - Balanceador de Carga con NGINX

Vagrant.configure("2") do |config|
  
  config.vm.box = "bento/ubuntu-20.04"

  # VM1 - Servidor Web 1
  config.vm.define "webserver1" do |web1|
    web1.vm.hostname = "webserver1"
    web1.vm.network "private_network", ip: "192.168.50.10"
    
    # Carpetas compartidas (rutas relativas desde load-balancer-nginx)
    web1.vm.synced_folder "../7mo/EDA2/Estructuras2/Qubo/Backend", "/home/vagrant/backend"
    web1.vm.synced_folder "../7mo/EDA2/Estructuras2/Qubo/anuel/dist", "/home/vagrant/frontend"
    
    web1.vm.provider "virtualbox" do |vb|
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
      vb.customize ["modifyvm", :id, "--natdnsproxy1", "on"]
      vb.memory = "1024"  # Más RAM para MongoDB + Node
      vb.cpus = 2
    end
    
    web1.vm.provision "shell", path: "scripts/webserver1.sh"
  end

  # VM2 - Servidor Web 2
  config.vm.define "webserver2" do |web2|
    web2.vm.hostname = "webserver2"
    web2.vm.network "private_network", ip: "192.168.50.20"
    
    # Carpetas compartidas (rutas relativas desde load-balancer-nginx)
    web2.vm.synced_folder "../7mo/EDA2/Estructuras2/Qubo/Backend", "/home/vagrant/backend"
    web2.vm.synced_folder "../7mo/EDA2/Estructuras2/Qubo/anuel/dist", "/home/vagrant/frontend"
    
    web2.vm.provider "virtualbox" do |vb|
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
      vb.customize ["modifyvm", :id, "--natdnsproxy1", "on"]
      vb.memory = "1024"  # Más RAM para Node
      vb.cpus = 2
    end
    
    web2.vm.provision "shell", path: "scripts/webserver2.sh"
  end

  # VM3 - Load Balancer
  config.vm.define "loadbalancer" do |lb|
    lb.vm.hostname = "loadbalancer"
    lb.vm.network "private_network", ip: "192.168.50.30"
    
    lb.vm.provider "virtualbox" do |vb|
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
      vb.customize ["modifyvm", :id, "--natdnsproxy1", "on"]
      vb.memory = "512"
      vb.cpus = 1
    end
    
    lb.vm.provision "shell", path: "scripts/loadbalancer.sh"
  end

end