require 'nas/inv/sales_order'
require "gdchart/graph"
require "tempfile"
require 'base64'
require 'cgi'
require 'stringio'

module NAS

module INV

class UpsShipmentsReport

    attr_reader :number_shipments

    def initialize( dte )
#	dte=d

	ups1=Array.new(24,0)
	ups2=Array.new(24,0)
	days=Array.new(7,0)
	@day_totals=Array[Array.new]
	@day_labels=Array.new

	@hour_totals=Array[Array.new,Array.new]
	@hour_labels=Array.new

	@number_shipments=0

	sql = "occured > to_date('#{(dte-(86400*7)).strftime('%Y%m%d')}','YYYYMMDD') " +
	    "and occured < to_date('#{(dte+86400).strftime('%Y%m%d')}','YYYYMMDD') order by occured"
	DBTables::UpsPackages.matching_sql( sql ).each { | p | 
	    days[ dte.yday-p.occured.yday ]+=1
	    if p.occured.yday == dte.yday
		if p.workstation == "ups-1"
		    ups1[ p.occured.hour ]+=1
		else
		    ups2[ p.occured.hour ]+=1
		end
		@number_shipments+=1
	    end
	}

	days.each_index{ | dt | 
	    if days[dt] > 0
		d=dte-(86400*dt)
		@day_totals.first.push( days[dt] )
		@day_labels.push( d.strftime("%a-%d/%m") )
	    end
	}
	

 	for i in 0..23 do
 	    if ups1[i] != 0 || ups2[i] != 0
 		if i > 12
 		    hour = i-12
 		else 
 		    hour=i
 		end
 		@hour_labels.push( hour.to_s )
 		@hour_totals[0].push(ups1[i])
 		@hour_totals[1].push(ups2[i])
 	    end
 	end
picklists_working(dte)
    end 


    def ups_hour_graph
	graph = get_graph
	graph.data=@hour_totals
	graph.labels=@hour_labels
 	graph.set_color = [0xb83838, 0x8080FF]
	graph.title = "Packages Shipped Per Hour."
 	graph.ytitle = "# Packages"
 	graph.xtitle = "Hour"
	output_graph( graph )
    end

    def ups_week_graph
	graph=get_graph
	graph.data=@day_totals
	graph.labels=@day_labels
 	graph.set_color = [0xb83838, 0x8080FF]
	graph.title = "Packages Shipped Per Day."
 	graph.ytitle = "# Packages"
 	graph.xtitle = "Date"
	graph.chart_type =GDChart::Graph::TYPE_3DBAR
	graph.hlc_style = GDChart::Graph::HLC_STYLE::I_CAP | GDChart::Graph::HLC_STYLE::CLOSE_CONNECTED
	output_graph( graph )
    end

    def get_graph
	graph = GDChart::Graph.new
 	graph.bg_color = 0xFFFFFF
 	graph.line_color = 0x000000
	graph.width=400
 	graph.height=300
	graph
    end


    def colors
	['#b83838','#8080FF','#63b838','#E7F12A','#2AF1DD']
    end

    def pick_lists_users
	@pick_names
    end

    def output_graph(graph)
	tf = Tempfile.new("ups-graph")
 	graph.draw( tf.path )
	file=tf.open
	buff=''
	file.each_byte {|byte| buff << byte}
	file.close
	Base64.encode64( buff )
    end


    def picklists_hour_graph
	graph=get_graph
	graph.data=@pick_values
	graph.labels=@pick_labels
 	graph.set_color = [0xb83838, 0x8080FF,0x63B838,0xE7f12A ]
	graph.title = "SO's Picked Per Hour."
 	graph.ytitle = "# SO"
 	graph.xtitle = "Hour"
	output_graph( graph )
    end

    def picklists_working(dte)

	sql="SELECT id,processor,#{DB.epoch('occured')} from so_proc_step where id in " \
	<< "( select picked from sales_order where sales_order.picked=so_proc_step.id) and " \
	<<  "occured > to_date('#{dte.strftime('%Y%m%d')}','YYYYMMDD') " \
	<< "and occured < to_date('#{(dte+86400).strftime('%Y%m%d')}','YYYYMMDD') order by occured"
	h_names=Hash.new
	res = DB.instance.exec( sql )
	res.each do | tuple |
	    rec=DBTables::SoProcStep.new( Util.DB2Hash( res, tuple ) )
	    if ! h_names.has_key? rec.processor
		h_names[ rec.processor ] = Array.new( 24,0 )
	    end
	    ary=h_names[ rec.processor ]
	    ary[ rec.occured.hour ]+=1
	end

	@pick_names=Array.new
	@pick_labels=Array.new
	@pick_values=Array.new
	h_names.each{ | name,ary | 
	    @pick_names.push(name)
	    @pick_values.push(ary)
	}

	not_founds=Array.new

	for i in 0..23
	    found=false

	    @pick_values.each{ | ary |
		if ary[i] > 0
		    found=true
		    break
		end
	    }
	    if found
		@pick_labels.push( i )
	    else
		not_founds.push(i)
	    end
	end
	not_founds.reverse.each{ | x |
	    @pick_values.each{ |ary| ary.delete_at( x ) }
	}

	@pick_labels.each_index{ | i |
	    @pick_labels[i]-=12 if @pick_labels[i] > 12
	    @pick_labels[i]=@pick_labels[i].to_s
	}
    end

end

end # module INV


end # module NAS
