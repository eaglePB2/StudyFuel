<!-- Signup modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_id" class="form-label">Partner ID:</label>
                        <input type="text" id="edit_id" name="edit_id" class="form-control" disabled>
                    </div>

                    <!-- Name (Owner Name) -->
                    <div class="mb-3">
                        <label for="edit_name" class="form-label">Partner Name (Owner Name):</label>
                        <input class="form-control" type="text" id="name" name="name" required
                            placeholder="Michael Zenaty">
                    </div>

                    <!-- Header Image (file upload) -->
                    <div class="mb-3">
                        <label for="edit_header_image" class="form-label">Header Image:</label>
                        <input type="file" id="edit_header_image" name="edit_header_image" accept="image/*">
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="edit_tags" class="form-label">Tags:</label>
                        <input type="text" class="form-control" placeholder="Malay food, Western food"
                            data-ub-tag-separator="," id="tags">
                        <small class="form-text text-muted">Example tags: Malay food, Western food</small>
                    </div>

                    <!-- Owner ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_owner_id" class="form-label">Shop Name:</label>
                        <select class="form-control" id="edit_owner_id" name="edit_owner_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="101">Owner 1</option>
                            <option value="102">Owner 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    {{-- <!-- Business Hour ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_business_hour_id" class="form-label">Business Hour ID:</label>
                        <select class="form-control" id="edit_business_hour_id" name="edit_business_hour_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="201">Business Hour 1</option>
                            <option value="202">Business Hour 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Address (Example: G1 ,Plaza Siswa) -->
                    <div class="mb-3">
                        <label for="edit_address" class="form-label">Address:</label>
                        <input class="form-control" type="text" id="address" name="address" required
                            placeholder="G1 ,Plaza Siswa, MMU">
                        <small class="form-text text-muted">Example address: G1 ,Plaza Siswa</small>
                    </div>

                    {{-- <!-- Rating ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_rating_id" class="form-label">Rating:</label>
                        <select class="form-control" id="edit_rating_id" name="edit_rating_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="401">Rating 1</option>
                            <option value="402">Rating 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_created" class="form-label">Created Date:</label>
                        <input type="text" id="edit_created" name="edit_created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_modified" class="form-label"> Last Modified:</label>
                        <input type="text" id="edit_modified" name="edit_modified" class="form-control" disabled>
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
    <script src="use-bootstrap-tag.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            const tagsInput = document.getElementById('tags');
            const tagsContainer = document.getElementById('tagsContainer');

            // Initialize UseBootstrapTag for tagsInput
            const tags = UseBootstrapTag(tagsInput);

            // Retrieve existing tags from the input value
            const existingTags = tags.getValue();

            // Create chips for existing tags
            existingTags.forEach(tag => {
                createTag(tag);
            });

            tagsInput.addEventListener('keypress', function (e) {
                if (e.key === 'Enter' && this.value.trim() !== '') {
                    const tag = this.value.trim();
                    createTag(tag);
                    tags.addValue(tag); // Add the tag to UseBootstrapTag
                    this.value = '';
                }
            });

            function createTag(tag) {
                const chip = document.createElement('div');
                chip.className = 'chip';
                chip.innerHTML = `
                    <span>${tag}</span>
                    <span class="closebtn" onclick="removeTag(this)">&times;</span>
                `;

                tagsContainer.appendChild(chip);
            }

            function removeTag(element) {
                const tagToRemove = element.previousElementSibling.textContent;
                tags.removeValue(tagToRemove); // Remove the tag from UseBootstrapTag
                tagsContainer.removeChild(element.parentNode);
            }
        });
    </script>
@endpush

