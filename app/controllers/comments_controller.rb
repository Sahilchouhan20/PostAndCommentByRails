class CommentsController < ApplicationController
  before_action :set_post, only: [:index, :create, :show, :update, :destroy]
  before_action :set_comment, only: [:show, :update, :destroy]

  def index
    @comments = @post.comments
    render json: { comments: @comments }
  end

  def show
    render json: { comment: @comment }
  end

  def new
    comment = current_user.comments.new(comment_params).merge(post_id: params[:post_id])
    if comment.save
      render json: { comment: comment }, status: :created
    else
      render json: { errors: comment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def create
    comment = @post.comments.new(comment_params)
    comment.user_id = current_user.id
    if comment.save
      render json: { comment: comment }, status: :created
    else
      render json: { errors: comment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if current_user == @comment.user && @comment.update(comment_params)
      render json: { comment: @comment }
    else
      render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    if @comment.destroy
      head :no_content
    else
      render json: { errors: "Post could not be deleted" }, status: :unprocessable_entity
    end
  end

  private

  def set_post
    @post = Post.find_by(id: params[:post_id])
    render json: { error: "Post not found" }, status: :not_found unless @post
  end

  def set_comment
    @comment = Comment.find_by(id: params[:id])
  end

  def comment_params
    params.require(:comment).permit(:content)
  end
end
