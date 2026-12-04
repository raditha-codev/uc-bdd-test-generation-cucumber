Feature: User lifecycle

  Background:
    Given http baseUri is /api/
    And I set http headers to:
    | Accept        | application/json  |
    | Content-Type  | application/json  |

  Scenario: Create, list, update, read, delete and no longer list a user
    # Create
    And I set http body to {"id":"lifecycle-7001","firstName":"Natasha","lastName":"Romanoff","age":34}
    When I POST /users
    Then http response code should be 201
    And http response body path $.id must be lifecycle-7001
    And http response body path $.firstName must be Natasha
    # Appears in the list
    When I GET /users
    Then http response code should be 200
    And http response body is typed as array using path $[?(@.id=='lifecycle-7001')] with length 1
    And http response body path $[?(@.id=='lifecycle-7001')].lastName must be ["Romanoff"]
    # Update
    And I set http body to {"id":"lifecycle-7001","firstName":"Natasha","lastName":"Barton","age":35}
    When I PUT /users/lifecycle-7001
    Then http response code should be 200
    And http response body path $.lastName must be Barton
    And http response body path $.age must be 35
    # GET shows the update
    When I mock third party api call GET /public/characters/lifecycle-7001 with return code 200, content type: application/json and body: {"comicName": "Black Widow", "city": "Moscow", "mainColor": ["black"]}
    And I GET /users/lifecycle-7001
    Then http response code should be 200
    And http response body path $.id must be lifecycle-7001
    And http response body path $.firstName must be Natasha
    And http response body path $.lastName must be Barton
    And http response body path $.age must be 35
    # Delete
    When I DELETE /users/lifecycle-7001
    Then http response code should be 200
    # GET returns 404
    When I GET /users/lifecycle-7001
    Then http response code should be 404
    # No longer listed
    When I GET /users
    Then http response code should be 200
    And http response body is typed as array using path $[?(@.id=='lifecycle-7001')] with length 0
