class PromptsController < ApplicationController
  before_action :set_prompt, only: %i[ show edit update destroy toggle_favorite ]

  # GET /prompts or /prompts.json
  def index
    keyword = params[:q]
    ai_tool_filter = params[:ai_tool]
    category_filter = params[:category]
    favorite_filter = params[:favorite]

    @prompts = Prompt.all
                     .search_by_keyword(keyword)
                     .filter_by_ai_tool(ai_tool_filter)
                     .filter_by_category(category_filter)
                     .filter_by_favorite(favorite_filter)
                     .order_by_favorite

    @search_keyword = keyword
    @ai_tool_filter = ai_tool_filter
    @category_filter = category_filter
    @favorite_filter = favorite_filter
    @available_categories = Prompt.available_categories
    @available_tags = Tag.all
    @tag_filter = params[:tags]
  end

  # GET /prompts/1 or /prompts/1.json
  def show
  end

  # GET /prompts/new
  def new
    @prompt = Prompt.new
  end

  # GET /prompts/1/edit
  def edit
  end

  # GET /prompts/1/duplicate
  def duplicate
    original_prompt = Prompt.find(params[:id])
    @prompt = original_prompt.dup
    @prompt.title = "#{original_prompt.title} (コピー)"
    render :new
  end

  # POST /prompts or /prompts.json
  def create
    @prompt = Prompt.new(prompt_params)

    respond_to do |format|
      if @prompt.save
        format.html { redirect_to @prompt, notice: "Prompt was successfully created." }
        format.json { render :show, status: :created, location: @prompt }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @prompt.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /prompts/1 or /prompts/1.json
  def update
    respond_to do |format|
      if @prompt.update(prompt_params)
        format.html { redirect_to @prompt, notice: "Prompt was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @prompt }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @prompt.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /prompts/1 or /prompts/1.json
  def destroy
    @prompt.destroy!

    respond_to do |format|
      format.html { redirect_to prompts_path, notice: "Prompt was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # PATCH/PUT /prompts/1/toggle_favorite
  def toggle_favorite
    @prompt.toggle_favorite!

    respond_to do |format|
      format.html { redirect_to request.referer || prompts_path }
      format.turbo_stream
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_prompt
      @prompt = Prompt.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def prompt_params
      params.require(:prompt).permit(:title, :content, :ai_tool, :category, :description)
    end
end
