
var ranklistBinding = new Shiny.InputBinding();

$.extend(ranklistBinding, {

  find: function(scope) {
    // find all instances of class rank-list-container
    return $(scope).find(".rank-list-container");
  },

  // this method will be called on initialization
  initialize: function(el){ },

  // this method will also be called on initialisation (to pass the intial state to input$...)
  // and each time when the callback is triggered via the event bound in subscribe
  getValue: function(el) { },

  setValue: function (el, data) {
    // console.log(data);
    if (data.text) {
      $(el).find(".rank-list-title").text(data.text);
    }

    if (data.labels) {
      // Find the list from the container, since inside a shiny module data.id
      // does not include the namespace
      const list = $(el).children(".rank-list");
      list.html(data.labels);
      const label_ids = list.children().map((idx, child) => {
        return $(child).attr("data-rank-id") || $.trim(child.innerHTML);
      }).toArray();
      Shiny.setInputValue(list.attr("id"), label_ids, {priority: 'event'});
    }

  },

  subscribe: function(el, callback) { },

  receiveMessage: function(el, data) {
    this.setValue(el, data);
  }

});


// register the binding so Shiny knows it exists
Shiny.inputBindings.register(ranklistBinding);




// ---- bucket list binding ----------------------------------------------------


var bucketlistBinding = new Shiny.InputBinding();

// Bucket lists with the same input overwrite each other's value. Warn once for
// each input, since this is easy to miss if they share a group_name.
var bucketlistDuplicates = new Map();

// The attribute is not called data-input-id, since shiny uses that instead of the
// id of the element.
function warnDuplicateBucketInput(el) {
  const input = $(el).attr("data-bucket-input-id");
  const same = $(".bucket-list-container").filter(function() {
    return $(this).attr("data-bucket-input-id") === input;
  });
  if (input === undefined || same.length < 2 || bucketlistDuplicates.has(input)) {
    return;
  }
  // the input_id of each rank list, to help find the bucket_list() in the code
  const lists = same.toArray().map(x => $(x).attr("data-bucket-rank-lists"));
  bucketlistDuplicates.set(input, lists);
  console.warn(
    'Duplicate bucket_list() input: "' + input + '" is set by more than one ' +
    "bucket_list(), so they overwrite each other's value. The bucket lists " +
    "contain these rank lists: " +
    lists.map((x, i) => "(" + (i + 1) + ") " + x).join("; ") + ". " +
    "Set a different `input_id` in each bucket_list(). You can still drag items " +
    "between them if they have the same `group_name`."
  );

  // Also warn in the R console. Send all the inputs so far, since Shiny only
  // keeps the last value if there is more than one at the same time.
  const duplicates = Array.from(
    bucketlistDuplicates, ([input, lists]) => ({input: input, lists: lists})
  );
  Shiny.initializedPromise.then(() => {
    Shiny.setInputValue(
      ".sortable_duplicate_input:sortablejs.duplicate_input", duplicates
    );
  });
}

$.extend(bucketlistBinding, {

  find: function(scope) {
    // find all instances of class bucket-list-container
    return $(scope).find(".bucket-list-container");
  },

  // this method will be called on initialization
  initialize: function(el){
    warnDuplicateBucketInput(el);
  },

  // this method will also be called on initialisation (to pass the intial state to input$...)
  // and each time when the callback is triggered via the event bound in subscribe
  getValue: function(el) { },

  setValue: function (el, data) {
    // console.log(data);
    if (data.header) {
      $(el).find(".bucket-list-header").text(data.header);
    }
  },


  subscribe: function(el, callback) { },

  receiveMessage: function(el, data) {
    this.setValue(el, data);
  }

});


// register the binding so Shiny knows it exists
Shiny.inputBindings.register(bucketlistBinding);
