
module NAS

class Printer
    
    attr_reader :name

    def initialize( name )
	@name=name
    end


    def output_file( file )
	$stderr.puts `lp -h #{NAS::LocalConfig::PRIMARY_PRINT_SERVER} -d #{name} #{file}`
    end

    def Printer.each_available
	`lpstat -h #{NAS::LocalConfig::PRIMARY_PRINT_SERVER} -a`.each_line do | printer |
	    if printer =~ /(.*)\saccepting/
		yield Printer.new( $1 )
	    end
	end
    end



end


end
