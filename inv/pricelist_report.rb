require 'nas/inv/sku'
require 'nas/pdf'

module NAS

module INV

class PricelistReport < NAS::PDF

    ITEM_W,DESC_W,P1_W,P2_W,P3_W,UM_W,SUPP_W,VPRT_W = *Array[ 40,110,15,15,15,15,20,30 ]
    def initialize
	super( 'L' )
	@time=Time.new
    end

    def compute
	return if @computed
	@computed=true
	oldcat=@category=''
	self.AliasNbPages
	self.SetFillColor( 204, 204, 204 )
	#self.AddPage
	self.SetAutoPageBreak( 0 )
	SetFont( 'Times','', 10 )
	res=DB.instance.exec("select item,descrip2,price,price2,price3,unitmeasre, supplier, vpartno, category from arinvt where upper(isbn) not like '%X%' and upper(item) not like '%SS' order by category,lower(descrip2)")

	res.result.each do |tuple|
	    @category=tuple.pop
	    if @category != oldcat
		@shaded=0
		self.AddPage
		AddBookMark( @category, 0 )
		oldcat=@category
	    end
	    if self.GetY > 200
		@shaded=0
		self.AddPage
	    end
	    layout_sku( *tuple )
	end

    end

   def display
	compute if ! @computed
	file=Tempfile.new('ship-form-display-')
	self.Output( file )
	file.flush
	`xpdf #{file.path}`
	file.unlink
    end


    def save
	compute if ! @computed
	file=File.new("#{filename}","w")
	self.Output( file )
	file.flush
    end

    def filename
	@time.strftime( "./%b-%Y.pdf" )
    end

    def bad_category_items
	ret=Array.new
	res=DB.instance.exec( "select item,category from arinvt where category in ( select category from arinvt where upper(isbn) not like '%X%' and upper(item) not like '%SS%' group by category having count(*) < 10 ) and upper(isbn) not like '%X%' and upper(item) not like '%SS%' order by category" )
	res.result.each do | tupl |
	    ret.push( tupl )
	end
	return ret;
    end

    def layout_sku( item, descrip,price,price2,price3,um,supplier, vpartno )
	Cell( DESC_W,6, descrip , 1, 0, 'L', @shaded )
	Cell( ITEM_W,6, item , 1, 0, 'L', @shaded )
	Cell( UM_W,  6, um , 1, 0, 'C', @shaded )
	Cell( P1_W,  6, sprintf('%.2f',price.to_f) , 1, 0, 'R', @shaded )
	Cell( P2_W,  6, sprintf('%.2f',price.to_f) , 1, 0, 'R', @shaded )
	Cell( P3_W,  6, sprintf('%.2f',price.to_f) , 1, 0, 'R', @shaded )
	Cell( SUPP_W,6, supplier , 1, 0, 'C', @shaded )
	Cell( VPRT_W, 6, vpartno , 1, 1, 'C', @shaded )
	@shaded = ( @shaded == 0  ? 1 : 0 )
    end

    def Header
	SetFont('Times','B',12)

	self.Text( 10,8, @category )

	SetXY( 10, 10 )
	self.SetFillColor( 131, 135, 160 )
	self.SetTextColor( 255, 255, 255 )
	Cell( DESC_W,6, 'Description' , 1, 0, 'L', 1 )
	Cell( ITEM_W,6, 'Item'        , 1, 0, 'L', 1 )
	Cell( UM_W,  6, 'U/M'         , 1, 0, 'C', 1 )
	Cell( P1_W,  6, 'Price 1'     , 1, 0, 'R', 1 )
	Cell( P2_W,  6, 'Price 2'     , 1, 0, 'R', 1 )
	Cell( P3_W,  6, 'Price 3'     , 1, 0, 'R', 1 )
	Cell( SUPP_W,6, 'Supplier'    , 1, 0, 'C', 1 )
	Cell( VPRT_W,6, 'VPartNo'     , 1, 1, 'C', 1 )
    end

    def Footer
	SetFont('Times','BI',12)
	SetXY( 10, 205 )
	Cell( 80,5,@time.strftime("Prepared: %B %e, %Y"), 0, 0,'L' )
	Cell( 150,5,"CONFIDENTIAL -- for Alliance Medical employee use only", 0, 0,'L' )
	Cell(0,5,"Page #{self.PageNo} / {nb}", 0, 0,'R' )
    end


 



end # class pricelist
end # module INV
end # module NAS

if __FILE__ == $0
    pdf=NAS::INV::PricelistReport.new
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
