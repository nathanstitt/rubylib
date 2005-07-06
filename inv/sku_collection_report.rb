require 'nas/user'
require 'nas/inv/sku_collection'
require 'nas/pdf'
require 'nas/spreadsheet/excel'
module NAS

module INV

class SkuCollectionPDFReport < NAS::PDF

    ITEM_W,DESC_W,UM_W,P1_W,LIM_W = *Array[ 35,100,15,20,30 ]
    attr_reader :user, :category

    def initialize( user, list, show_cats=false )
	super( 'P' )
	@user=user
	@list=list
	@time=Time.new

	self.SetAutoPageBreak( 0 )
	self.AliasNbPages
	self.SetFillColor( 204, 204, 204 )
	@shaded=0
	oldcat=@category=nil
	SetFont( 'Times','', 10 )
	@list.each do | ref |
	    if show_cats 
		@category=ref.category.name
		if  @category != oldcat
		    @shaded=0
		    self.AddPage
		    AddBookMark( @category, 0 )
		    oldcat=@category
		end
	    end
	    if self.GetY.nil? || self.GetY > 200
		@shaded=0
		self.AddPage
	    end
	    layout_sku( ref )
	end
    end

    def output
	self.Output
    end

    def table_width
	ret=ITEM_W+DESC_W+UM_W+P1_W
	ret+=LIM_W if @list.is_a? CorpList
	return ret
    end

   def display
	file=Tempfile.new('corp_list_report')
	self.Output( file )
	file.flush
	`xpdf #{file.path}`
	file.unlink
    end


    def save
	file=File.new("#{filename}","w")
	self.Output( file )
	file.flush
    end

    def filename
	@time.strftime( "./%b-%Y.pdf" )
    end

    def layout_sku( ref )
	sku=ref.sku
	Cell( ITEM_W,6, sku.code , 1, 0, 'L', @shaded )
	Link( 10, self.GetY, table_width, 6, "#{NAS::LocalConfig::SITE_ADDRESS}catalog/item/#{ref.category_id}/#{ref.item_id}" )
	Cell( DESC_W,6, sku.descrip , 1, 0, 'L', @shaded )
	Cell( UM_W,  6, sku.um , 1, 0, 'C', @shaded )
	if @list.is_a? CorpList
	    Cell( P1_W,  6, sku.price( @user ).pretty_s , 1, 0, 'R', @shaded )
	    if ref.extra.only_state && ! ref.extra.only_state.empty?
		Cell( LIM_W, 6, ref.extra.numerical_limit , 1, 1, 'C', @shaded )
		SetFont( 'Times','I', 10 )
		Cell( table_width, 6, "Only States: #{ref.extra.only_state}" , 1, 1, 'R', @shaded )
	    else
		Cell( LIM_W, 6, ref.extra.numerical_limit , 1, 1, 'C', @shaded )
	    end
	else
	    Cell( P1_W,  6, sku.price( @user ).pretty_s , 1, 1, 'R', @shaded )
	end
	@shaded = ( @shaded == 0  ? 1 : 0 )
    end

    def Header
	SetFont('Times','BI',12)
	SetXY( 10, 10 )
	Cell( self.table_width ,5,self.page_heading, 0, 1,'R' )
	self.SetFillColor( 131, 135, 160 )
	self.SetTextColor( 255, 255, 255 )
	Cell( ITEM_W,6, 'Item'        , 1, 0, 'L', 1 )
	Cell( DESC_W,6, 'Description' , 1, 0, 'L', 1 )
	Cell( UM_W,  6, 'U/M'         , 1, 0, 'C', 1 )
	if @list.is_a? CorpList
	    Cell( P1_W,  6, 'Price'       , 1, 0, 'R', 1 )
	    Cell( LIM_W, 6, 'Num/Days'       , 1, 1, 'C', 1 )
	else
	    Cell( P1_W,  6, 'Price'       , 1, 1, 'R', 1 )
	end
      end

    def Footer
	SetFont('Times','BI',12)
	SetXY( 10, 260 )
	Cell( 80,5,@time.strftime("Prepared: %B %e, %Y"), 0, 0,'L' )
	Cell( table_width-80,5,"Page #{self.PageNo} / {nb}", 0, 0,'R' )
    end


end # class pricelist


class SkuCollectionXlsReport

    def initialize( user,list )
	@user=user
	@list=list
	@output=StringIO.new
	@path='/tmp/corplist' + $$.to_s + '.xls' 
	@report=Spreadsheet::Excel.new( @path )

#	@report.set_custom_color( 40,255,102, 0 )
	default = @report.add_format
	centered = @report.add_format( :text_h_align=>2 )
	right = @report.add_format( :text_h_align=>3 )
	heading = @report.add_format( :bold=>1,:underline=>1 )
	url = @report.add_format( :color=>"blue", :bold=>0,:underline=>1, :text_h_align=>2 )

	ws = @report.add_worksheet( @user.code )
	ws.format_column( 0, 5, centered )
	ws.format_column( 1, 15, default )
	ws.format_column( 2, 65, default )
	ws.format_column( 3, 10, centered )
	ws.format_column( 4, 15, right )
	ws.format_column( 5, 65, default )
	ws.write(0,0,['View','Item','Description','U/M','Price','Category']  )
	if @list.is_a? CorpList
	    ws.format_column( 6, 30, default )
	    ws.write(0,6, 'Limits' ) 
	end
	ws.format_row( 0, 18, heading )
	y=1
	@list.each do | ref |
	    sku=ref.sku
	    ws.write_url(y, 0, NAS::LocalConfig::SITE_ADDRESS + 'catalog/item/' + ref.category_id.to_s + '/' +  ref.item_id.to_s ,'X',url )
	    ws.write( y,1,[ sku.code,sku.descrip, sku.um, sku.price(user).to_f,ref.category.name ] )
	    if @list.is_a? CorpList
		ws.write( y,6, ref.extra.to_s )
	    end
	    y+=1
	end
	@report.close
	File.new( @path ).each_line{ | b | @output.write b }
	File.unlink( @path )
    end

    def output
	@output.string
    end

    def display
	f=Tempfile.new 'listing'
	f.write @output.string
	f.flush
	`gnumeric #{f.path}`
	f.unlink
    end

end

class SkuCollectionGenericPDFReport < SkuCollectionPDFReport
    def page_heading
	self.category
    end
end

class SkuCollectionPersonalizedPDFReport < SkuCollectionPDFReport
    def page_heading
	"Alliance Medical Items listing for: #{self.user.name}"
    end
end


class SkuCollectionReport

    def initialize( user,list )
	@user=user
	@list=list
    end

    def asPDF
	@pdf=SkuCollectionPersonalizedPDFReport.new( @user,@list ) if ! @pdf
	return @pdf
    end

    def asXLS
	@xls=SkuCollectionXlsReport.new(@user,@list ) if ! @xls
	return @xls
    end

end


class CategorizedSkuCollectionReport < SkuCollectionReport

    def initialize( user,list )
	@user=user
	@list=list
	@list.sort{ |x,y|
		  if ( x.category && y.category )
		      x.category.name <=> y.category.name
		  else
		      x.category_id <=> y.category_id
		  end
	      }
	$stderr.puts @list

    end

    def asPDF
	@pdf=SkuCollectionGenericPDFReport.new( @user,@list,true ) if ! @pdf
	return @pdf
    end

    def asXLS
	@xls=SkuCollectionXlsReport.new(@user,@list ) if ! @xls
	return @xls
    end
end



end # module INV
end # module NAS

if __FILE__ == $0
    pdf=NAS::INV::CorplistReport.new
    bad=pdf.bad_category_items
    if ! bad.empty?
	puts "The following items are in a category with less than 10 items in it.\nTherefore, the category almost certainly is incorrect."
	bad.each{ | b | 
	    $stderr.puts sprintf("%-20s%s",b.first,b.last)
	}
    end
    if File.exists? pdf.filename
	$stderr.puts "#{pdf.filename} exists, and I'm cowardly refusing to overwrite it.\nPlease move it away."
    else
	pdf.save
    end
end

