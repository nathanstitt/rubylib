require 'stringio'
require 'nas/pdf'
require 'nas/customer'
require 'nas/inv/sku'
require 'nas/spreadsheet/excel'

module NAS

module INV

class SKU
    attr_accessor :item_id, :category
end

class CustomerPricelistPDF < NAS::PDF

    ITEM_W,DESC_W,UM_W,P1_W = *Array[ 35,120,15,20 ]

    def initialize( user, skus )
	super( 'P' )

	@user=user

	@time=Time.new

	self.SetAutoPageBreak( 0 )

	oldcat=''

	self.AliasNbPages
	self.SetFillColor( 204, 204, 204 )
	@shaded=0
	SetFont( 'Times','', 10 )

	skus.each do | @sku |
	    if @sku.category != oldcat
		@shaded=0
		self.AddPage
		AddBookMark( @sku.category, 0 )
		oldcat=@sku.category
	    end

	    if self.GetY > 250
		@shaded=0
		self.AddPage
	    end
	    layout_sku( @sku )

	end
    end

    def output
	self.Output
    end

    def table_width
	ret=ITEM_W+DESC_W+UM_W+P1_W
	return ret
    end

    def display
	file=Tempfile.new('customer_pricelist')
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
	'./' + @user.code + '-' + @time.strftime( "%b-%Y.pdf" )
    end

    def layout_sku( sku )
	Cell( ITEM_W,6, sku.code , 1, 0, 'L', @shaded )
	if sku.item_id
	    Link( 10, self.GetY, table_width, 6, "#{NAS::LocalConfig::SITE_ADDRESS}catalog/item/#{sku.item_id}" )
	end
	Cell( DESC_W,6, sku.descrip , 1, 0, 'L', @shaded )
	Cell( UM_W,  6, sku.um , 1, 0, 'C', @shaded )
	Cell( P1_W,  6, self.price(sku).pretty_s , 1, 1, 'R', @shaded )
	@shaded = ( @shaded == 0  ? 1 : 0 )
    end

    def price(sku)
	sku.price(@user)
    end

    def Header
	SetFont('Times','B',12)
	SetXY( 10, 10 )
	Cell( 0,5,"Alliance Medical Items listing for: #{@user.name}", 0, 1,'C' )
	self.SetFillColor( 131, 135, 160 )
	self.SetTextColor( 255, 255, 255 )
	Cell( ITEM_W,6, 'Item'        , 1, 0, 'L', 1 )
	Cell( DESC_W,6, 'Description' , 1, 0, 'L', 1 )
	Cell( UM_W,  6, 'U/M'         , 1, 0, 'C', 1 )
	Cell( P1_W,  6, 'Price'       , 1, 1, 'R', 1 )
    end

    def Footer
	SetFont('Times','BI',12)
	SetXY( 10, 260 )
	Cell( 80,5,@time.strftime("Prepared: %B %e, %Y"), 0, 0,'L' )
	Cell( table_width-80,5,"Page #{self.PageNo} / {nb}", 0, 0,'R' )
    end


end # class CustomerPricelistPDF

class CustomerPricelistXLS
# 
    def initialize( user, skus )
	@user=user

	@output=StringIO.new
	@path='/tmp/corplist' + $$.to_s + '.xls' 
	@report=Spreadsheet::Excel.new( @path )

	default = @report.add_format
	centered = @report.add_format( :text_h_align=>2 )
	right = @report.add_format( :text_h_align=>3 )
	heading = @report.add_format( :bold=>1,:underline=>1 )
	url = @report.add_format( :color=>"blue", :bold=>0,:underline=>1, :text_h_align=>2 )

	ws = @report.add_worksheet( @user.code )
	ws.format_column( 0, 5, centered )
	ws.format_column( 1, 15, default )
	ws.format_column( 2, 40, default )
	ws.format_column( 3, 65, default )
	ws.format_column( 4, 10, centered )
	ws.format_column( 5, 15, right )
	ws.write(0,0,['View','Item','Category','Description','U/M','Price']  )
	ws.format_row( 0, 18, heading )
	y=1
	skus.each do | sku |
	    if sku.item_id
		ws.write_url(y, 0, NAS::LocalConfig::SITE_ADDRESS + 'catalog/item/' +  sku.item_id.to_s ,'X',url )
	    else
		ws.write_url(y, 0, '-' )
	    end
	    ws.write( y,1,[ sku.code,sku.category,sku.descrip, sku.um, self.price(sku).to_f ] )
	    y+=1
	end
	@report.close
	File.new( @path ).each_line{ | b | @output.write b }
	File.unlink( @path )
    end

    def price(sku)
	sku.price(@user)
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

class CustomerPriceList < CustomerPricelistPDF

    def initialize(user,skus)
	@user=user
	@skus=skus
	super(@user,@skus)
    end

    def bad_category_items
	ret=Array.new
	res=DB.instance.exec( "select item,category from arinvt where category in ( select category from arinvt where upper(isbn) not like '%X%' and upper(item) not like '%SS%' group by category having count(*) < 10 ) and upper(isbn) not like '%X%' and upper(item) not like '%SS%' order by category, descrip limit 100" )
	res.result.each do | tupl |
	    ret.push( tupl )
	end
	return ret;
    end

    def asPDF
self
    end

    def asXLS
	@xls=CustomerPricelistXLS.new( @user, @skus ) if ! @pdf
	return @xls
    end

end # class CustomerPriceList


class UnClothedCustomerPriceList < CustomerPriceList
    def initialize(user)
	res=NAS::DB.instance.exec("SELECT (SELECT c.id from item c, sku_items d where c.id = d.item and d.sku = a.id limit 1),b.category,a.* from sku a, arinvt b where upper(a.isbn) not like '%X%' and upper(a.isbn) not like '%AD%'and upper(a.isbn) not like '%MD%' and upper(a.code) not like '%SS' and a.code=b.item and b.category != 'CLOTHING & PROTECTIVE EQUIPMENT' order by b.category, a.descrip")
	skus=Array.new
	res.result.each do | tupl |
	    h=Util.DB2Hash( res, tupl )
	    sku=NAS::INV::SKU.new( h )
	    sku.item_id = tupl[0].to_i if ! tupl[0].nil?
	    sku.category = tupl[1]
	    skus.push sku 
	end
	super( user, skus )
    end
end


class CompleteCustomerPriceList < CustomerPriceList
    def initialize(user)
	res=NAS::DB.instance.exec("SELECT (SELECT c.id from item c, sku_items d where c.id = d.item and d.sku = a.id limit 1),b.category,a.* from sku a, arinvt b where upper(a.isbn) not like '%X%' and upper(a.isbn) not like '%AD%'and upper(a.isbn) not like '%MD%' and upper(a.code) not like '%SS' and a.code=b.item order by b.category, a.descrip")
	skus=Array.new
	res.result.each do | tupl |
	    h=Util.DB2Hash( res, tupl )
	    sku=NAS::INV::SKU.new( h )
	    sku.item_id = tupl[0].to_i if ! tupl[0].nil?
	    sku.category = tupl[1]
	    skus.push sku 
	end
	super( user, skus )
    end
end



class VAPCustomerPriceList < CustomerPriceList
    def initialize
	sql=<<-EOS
	   SELECT (SELECT c.id from item c, sku_items d where c.id = d.item and d.sku = a.id limit 1),b.category,a.* from sku a, arinvt b
	      where
	a.level5 = '5' and a.code=b.item and 
	upper(a.isbn) not like '%X%' and upper(a.isbn) not like '%AD%'and upper(a.isbn) not like '%MD%' and upper(a.code) not like '%SS'
	      order
	by b.category, a.descrip
        EOS
	res=NAS::DB.instance.exec(sql)
	skus=Array.new
	res.result.each do | tupl |
	    h=Util.DB2Hash( res, tupl )
	    sku=NAS::INV::SKU.new( h )
	    sku.item_id = tupl[0].to_i if ! tupl[0].nil?
	    sku.category = tupl[1]
	    skus.push sku
	end

	super( nil,skus )
    end

    def price(sku)
	sku.price5
    end

    def Header
	SetFont('Times','I',10)
	SetXY( 10, 5 )
	Cell( table_width,5,@sku.category, 0, 1,'R' )
	SetFont('Times','B',12)
	Cell( 0,5,"Alliance Medical Items listing for VAP Members", 0, 1,'C' )
	self.SetFillColor( 131, 135, 160 )
	self.SetTextColor( 255, 255, 255 )
	Cell( ITEM_W,6, 'Item'        , 1, 0, 'L', 1 )
	Cell( DESC_W,6, 'Description' , 1, 0, 'L', 1 )
	Cell( UM_W,  6, 'U/M'         , 1, 0, 'C', 1 )
	Cell( P1_W,  6, 'Price'       , 1, 1, 'R', 1 )
    end

    def Footer
	SetFont('Times','BI',12)
	SetXY( 10, 260 )
	Cell( 50,5,@time.strftime("Prepared: %B %e, %Y"), 0, 0,'L' )
	SetFont('Times','B',12)
	Cell( 80,5,"Confidential - for VAP Members only", 0, 0,'C' )
	SetFont('Times','BI',12)
	Cell( table_width-130,5,"Page #{self.PageNo} / {nb}", 0, 0,'R' )
    end

end

end # module INV

end # module NAS



