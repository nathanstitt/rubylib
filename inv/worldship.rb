
require 'socket'
require 'nas/customer'
module NAS

module INV


    module WorldShip

	def WorldShip.GetHost
	    LocalConfig::UPS_WORLDSHIP_IP
	end

	def WorldShip.GetSocket
	    if DEBUG
	    	return $stderr
	    else
		TCPSocket.new( WorldShip.GetHost, LocalConfig::UPS_WORLDSHIP_PORT )
	    end
	end

	def WorldShip.CloseSocket(sock)
	    if ! DEBUG
		sock.shutdown
	    end
	end


	def WorldShip.set_weight( weight )
	    sock=WorldShip.GetSocket
	    sock.puts "SETWEIGHT" 
	    sock.puts sprintf('%.1f',weight)
	    WorldShip.CloseSocket(sock)
	end

	def WorldShip.set_address( so )
	    begin
		customer = Customer.find( so.custno )
	    rescue

	    end
	    sock=WorldShip.GetSocket
	    sock.puts "NEWSHIPMENT"
	    sock.puts so.ship_addr.name
	    sock.puts so.ship_addr.line1
	    sock.puts so.ship_addr.line2
	    sock.puts so.ship_addr.city
	    sock.puts so.ship_addr.state
	    sock.puts so.ship_addr.zip
	    if customer
		sock.puts customer.phone
	    else
		sock.puts
	    end
	    sock.puts
	    sock.puts so.number
	    sock.puts so.pk.to_s + ':1'
	    WorldShip.CloseSocket(sock)
	end

	def WorldShip.add_package( so, weight )
	    sock=WorldShip.GetSocket
	    sock.puts "ADDPACKAGE" 
	    sock.puts so.pk.to_s + ':' + so.num_packages.to_s
	    sock.puts sprintf('%.1f',weight)
	    WorldShip.CloseSocket(sock)
	end


	def WorldShip.complete_shipment( so, weight )
	    sock=WorldShip.GetSocket
	    sock.puts "COMPLETESHIPMENT"
	    sock.puts so.pk.to_s + ':' + so.num_packages.to_s
	    sock.puts sprintf('%.1f',weight)
	    WorldShip.CloseSocket(sock)
	end

    end

end

end
