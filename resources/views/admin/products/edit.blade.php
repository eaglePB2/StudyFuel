<!-- Edit modal content for Products -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="{{ route('products.update', ['product' => $product->id]) }}" id="editForm" enctype="multipart/form-data">
                    @csrf
                    @method('PUT')

                    <!-- Product ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="product_id" class="form-label">Product ID:</label>
                        <input type="text" id="product_id" name="product_id" class="form-control" value="{{ $product->id }}" disabled>
                    </div>

                    <!-- Partner ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="partner_id" class="form-label">Partner ID:</label>
                        <input class="form-control" type="text" id="partner_id" name="partner_id" value="{{ $product->partner_id }}" disabled>
                    </div>

                    <!-- Partner Name (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="partner_name" class="form-label">Partner Name:</label>
                        <input class="form-control" type="text" id="partner_name" name="partner_name" value="{{ $product->partner->name }}" disabled>
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="tags" class="form-label">Tags:</label>
                        <div id="tagsContainer" class="chip-container">
                            <!-- Tags will be dynamically added here -->
                            @foreach ($product->tags as $tag)
                                <div class="chip">
                                    <span>{{ $tag->name }}</span>
                                    <!-- You may add a delete button here if needed -->
                                </div>
                            @endforeach
                        </div>
                        <input type="text" id="tagsInput" class="form-control" placeholder="Type and press ',' to create new tags." data-ub-tag-separator=",">
                        <small class="form-text text-muted">Example: Malay food, Western food</small>
                    </div>

                    <!-- Description -->
                    <div class="mb-3">
                        <label for="description" class="form-label">Description:</label>
                        <textarea class="form-control" id="description" name="description" rows="3" required>{{ $product->description }}</textarea>
                    </div>

                    <!-- Price -->
                    <div class="mb-3">
                        <label for="price" class="form-label">Price:</label>
                        <input class="form-control" type="text" id="price" name="price" value="{{ $product->price }}" required>
                    </div>

                    <!-- Offer ID -->
                    <div class="mb-3">
                        <label for="offer_id" class="form-label">Offer ID:</label>
                        <input class="form-control" type="text" id="offer_id" name="offer_id" value="{{ $product->offer_id }}" required>
                    </div>

                    <!-- Capsule Image (file upload) -->
                    <div class="mb-3">
                        <label for="capsule_image" class="form-label">Capsule Image:</label>
                        <input type="file" id="capsule_image" name="capsule_image" accept="image/*">
                    </div>

                    <!-- Duration -->
                    <div class="mb-3">
                        <label for="duration" class="form-label">Duration:</label>
                        <input class="form-control" type="text" id="duration" name="duration" value="{{ $product->duration }}" required>
                    </div>

                    <!-- Status -->
                    <div class="mb-3">
                        <label for="status" class="form-label">Status:</label>
                        <input class="form-control" type="text" id="status" name="status" value="{{ $product->status }}" required>
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control" value="{{ $product->created_at }}" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" value="{{ $product->updated_at }}" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        let ajaxRequestEdit;
        var arrEdit = [];
        var counterEdit = 0;
        const tagsInput = document.getElementById('tagsInput');
        const tagsContainer = document.getElementById('tagsContainer');

        tagsInput.addEventListener('keydown', function(e) {
            if (e.key === ',' && this.value.trim() !== '') {
                const tag = this.value.trim();
                arrEdit.push(tag);
                createTag(tag, counterEdit);
                this.value = ""; // Clear the input field after adding the tag
                e.preventDefault();
            }
        });

        function createTag(tag, index) {
            const chip = document.createElement('div');
            chip.className = 'chip';
            chip.innerHTML = `
                <span>${tag}</span>
                <span class="closebtn" onclick="removeTag(this, ${index})">&times;</span>
            `;
            tagsContainer.appendChild(chip);
            counterEdit++;
        }

        function removeTag(element, index) {
            tagsContainer.removeChild(element.parentNode);
            arrEdit.splice(index, 1);

            // Check if there are no more tags, reset arrEdit to an empty array
            if (tagsContainer.childElementCount === 0) {
                arrEdit = [];
            }
        }

        $(document).ready(function() {
            $('#editForm').on('submit', function(e) {
                e.preventDefault();

                // Create an array of serialized tags
                var tagsArray = arrEdit.map(function(tag) {
                    return 'tags[]=' + encodeURIComponent(tag);
                });

                // Join the array into a string
                var tagsString = tagsArray.join('&');
                var form = $(this).serialize() + '&' + tagsString;
                var url = $(this).attr('action');

                Swal.fire({
                    title: 'Processing...',
                    text: 'Please wait while we are processing your request.',
                    showCloseButton: false,
                    showCancelButton: false,
                    showConfirmButton: false,
                    allowOutsideClick: false,
                    allowEscapeKey: false,
                    allowEnterKey: false,
                    timerProgressBar: true,
                    willOpen: () => {
                        Swal.showLoading();
                        ajaxRequestEdit = $.ajax({
                            type: 'POST',
                            url: url,
                            data: form,
                            dataType: 'json',
                            success: function(response) {
                                if (response.success) {
                                    Swal.close();
                                    Swal.fire({
                                        icon: 'success',
                                        title: 'Success!',
                                        text: response.success,
                                        timer: 5000,
                                    }).then((result) => {
                                        location.reload();
                                    });
                                }
                            },
                            error: function(xhr, status, error) {
                                Swal.close();
                                const errorMessages = xhr.responseJSON.errors;
                                const formattedErrorMessages = errorMessages ? errorMessages.join('<br>') : 'Unknown error';
                                Swal.fire({
                                    icon: 'error',
                                    title: 'Error!',
                                    html: formattedErrorMessages,
                                    timer: 5000,
                                    showCloseButton: true,
                                });
                            }
                        });
                    },
                });
            });
        });
    </script>
@endpush
